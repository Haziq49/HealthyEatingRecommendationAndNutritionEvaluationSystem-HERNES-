<%-- Nutrition Evaluation --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.RecipeNutrient"%>
<%@page import="model.Recipe"%>
<%@page import="model.User"%>
<%@page import="dao.RecommendationPreferenceDAO"%>
<%@page import="model.RecommendationPreference"%>

<%
    request.setAttribute("activePage", "nutrition");
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

    Recipe recipe = (Recipe) request.getAttribute("recipe");
    List<RecipeNutrient> nutrients = (List<RecipeNutrient>) request.getAttribute("nutrients");
    List<Recipe> searchResults = (List<Recipe>) request.getAttribute("searchResults");
    String searchKeyword = (String) request.getAttribute("searchKeyword");
    String errorMsg = (String) request.getAttribute("errorMessage");

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        initials = parts[0].substring(0, 1).toUpperCase() + (parts.length > 1 ? parts[1].substring(0, 1).toUpperCase() : "");
    }

    // Load demographics for charting
    double userTargetKcal = 0.0;
    boolean userHasTargets = false;
    RecommendationPreferenceDAO prefDAO = new RecommendationPreferenceDAO();
    RecommendationPreference preference = prefDAO.getPreferencesByUserID(user.getUserID());

    if (preference != null) {
        int age = preference.getAge();
        double height = preference.getHeight();
        double weight = preference.getWeight();
        String gender = preference.getGender();
        String al = preference.getActivityLevel() != null ? preference.getActivityLevel() : "";
        String dg = preference.getDietaryGoal() != null ? preference.getDietaryGoal() : "";

        userHasTargets = age > 0 && height > 0 && weight > 0 && gender != null && !gender.isEmpty();
        if (userHasTargets) {
            double bmr;
            if ("Male".equalsIgnoreCase(gender)) {
                bmr = 10 * weight + 6.25 * height - 5 * age + 5;
            } else {
                bmr = 10 * weight + 6.25 * height - 5 * age - 161;
            }

            double multiplier = 1.2;
            if ("Moderate".equalsIgnoreCase(al)) {
                multiplier = 1.4;
            } else if ("High".equalsIgnoreCase(al)) {
                multiplier = 1.725;
            }
            double tdee = bmr * multiplier;

            if ("Weight Loss".equalsIgnoreCase(dg)) {
                userTargetKcal = tdee - 500;
            } else if ("Muscle Gain".equalsIgnoreCase(dg)) {
                userTargetKcal = tdee + 300;
            } else {
                userTargetKcal = tdee;
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Nutrition Evaluation | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Nutrition Evaluation</h1>
      <p>Search a verified recipe to view its full nutritional breakdown.</p>
    </div>
    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes">
      <i class="bi bi-arrow-left"></i> Back to Recipes
    </a>
  </div>
</div>

<!-- Search Bar -->
<div class="pita-card mb-24">
  <div class="pita-card-body">
    <form action="${pageContext.request.contextPath}/NutritionServlet" method="get">
      <input type="hidden" name="action" value="searchRecipes">
      <div style="display:flex;gap:10px;max-width:600px;">
        <div class="table-search" style="flex:1;">
          <i class="bi bi-search search-icon"></i>
          <input type="text" name="q" placeholder="Search recipe name..." value="<%= searchKeyword != null ? searchKeyword : "" %>">
        </div>
        <button type="submit" class="btn btn-primary">
          <i class="bi bi-search"></i> Search
        </button>
      </div>
    </form>
  </div>
</div>

<% if (errorMsg != null) { %>
<div class="pita-alert pita-alert-danger mb-16">
  <i class="bi bi-exclamation-circle-fill"></i> <%= errorMsg %>
</div>
<% } %>

<!-- Search Results -->
<% if (searchResults != null) { %>
<div class="table-container mb-24">
  <div class="table-toolbar">
    <div class="fw-600">Search Results</div>
    <span class="text-muted fs-13"><%= searchResults.size() %> found</span>
  </div>
  <div style="overflow-x:auto;">
    <table class="pita-table">
      <thead>
        <tr>
          <th>Recipe Name</th>
          <th>Instructions (preview)</th>
          <th style="width:160px;">Action</th>
        </tr>
      </thead>
      <tbody>
        <% if (!searchResults.isEmpty()) {
            for (Recipe result : searchResults) { %>
        <tr>
          <td class="fw-600"><%= result.getRecipeName() %></td>
          <td class="text-muted fs-13" style="max-width:300px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
            <%= result.getInstruction() != null ? result.getInstruction() : "—" %>
          </td>
          <td>
            <a class="btn btn-primary btn-sm"
               href="${pageContext.request.contextPath}/NutritionServlet?action=evaluate&recipeID=<%= result.getRecipeID() %>">
              <i class="bi bi-bar-chart-line"></i> Evaluate
            </a>
          </td>
        </tr>
        <% } } else { %>
        <tr>
          <td colspan="3">
            <div class="empty-state" style="padding:30px;">
              <div class="empty-state-icon" style="width:56px;height:56px;font-size:24px;"><i class="bi bi-search"></i></div>
              <h3 style="font-size:15px;">No recipes matched</h3>
              <p>Try a different search term.</p>
            </div>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
  </div>
</div>
<% } %>

<!-- Nutrients Display -->
<% if (recipe != null) { %>
<div class="pita-card">
  <div class="pita-card-header" style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px;">
    <div>
      <h3><i class="bi bi-clipboard2-pulse-fill text-primary me-2"></i>Nutrition Information</h3>
      <p style="margin-bottom:0;">Nutritional breakdown for: <strong><%= recipe.getRecipeName() %></strong> (Whole Recipe)</p>
    </div>
    <%
        RecipeNutrient energyNutrient = null;
        if (nutrients != null) {
            for (RecipeNutrient n : nutrients) {
                if (n.getSubNutrientName() != null && 
                   (n.getSubNutrientName().equalsIgnoreCase("Energy") || 
                    n.getSubNutrientName().equalsIgnoreCase("Calories") || 
                    n.getSubNutrientName().toLowerCase().contains("kcal"))) {
                    energyNutrient = n;
                    break;
                }
            }
        }
        if (energyNutrient != null) {
    %>
    <div style="background:rgba(46, 125, 50, 0.1);color:#2E7D32;padding:12px 20px;border-radius:12px;text-align:center;border:1px solid rgba(46, 125, 50, 0.2);">
      <div style="font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:0.5px;margin-bottom:4px;">Total Calories</div>
      <div style="font-size:26px;font-weight:800;line-height:1;"><%= String.format("%.0f", energyNutrient.getNutrientValue()) %> <span style="font-size:14px;font-weight:600;"><%= energyNutrient.getUnit() %></span></div>
    </div>
    <% } %>
  </div>

  <% if (nutrients != null && !nutrients.isEmpty()) { 
      double proteinVal = 0.0;
      double fatVal = 0.0;
      double carbVal = 0.0;
      double energyVal = 0.0;

      for (RecipeNutrient n : nutrients) {
          String name = n.getSubNutrientName();
          if (name != null) {
              if (name.equalsIgnoreCase("Protein")) {
                  proteinVal = n.getNutrientValue();
              } else if (name.equalsIgnoreCase("Fat") || name.equalsIgnoreCase("Total Fat")) {
                  fatVal = n.getNutrientValue();
              } else if (name.equalsIgnoreCase("Carbohydrate") || name.equalsIgnoreCase("Carbohydrates") || name.equalsIgnoreCase("Carbs")) {
                  carbVal = n.getNutrientValue();
              } else if (name.equalsIgnoreCase("Energy") || name.equalsIgnoreCase("Calories") || name.toLowerCase().contains("kcal")) {
                  energyVal = n.getNutrientValue();
              }
          }
      }
      
      double proteinKcal = proteinVal * 4;
      double carbKcal = carbVal * 4;
      double fatKcal = fatVal * 9;
  %>
  <div class="pita-card-body">
    <div class="row g-4">
      <div class="col-lg-6 col-12">
        <div style="overflow-x:auto;">
          <table class="pita-table">
            <thead>
              <tr>
                <th>Nutrient</th>
                <th>Value</th>
                <th>Unit</th>
              </tr>
            </thead>
            <tbody>
              <%
                  String currentCategory = "";
                  for (RecipeNutrient nutrient : nutrients) {
                      if (!nutrient.getNutrientName().equals(currentCategory)) {
                          currentCategory = nutrient.getNutrientName();
              %>
              <tr class="section-divider">
                <td colspan="3"><%= currentCategory %></td>
              </tr>
              <% } %>
              <tr>
                <td><%= nutrient.getSubNutrientName() %></td>
                <td class="fw-600"><%= String.format("%.2f", nutrient.getNutrientValue()) %></td>
                <td><span class="badge badge-secondary"><%= nutrient.getUnit() %></span></td>
              </tr>
              <% } %>
            </tbody>
          </table>
        </div>
      </div>
      
      <div class="col-lg-6 col-12 d-flex flex-column gap-4">
        <!-- Donut Chart Card -->
        <div class="pita-card bg-light border-0 shadow-none p-3">
          <h4 style="font-size: 13.5px; font-weight: 600; margin-bottom: 12px; text-align: center; color: var(--text);">Macronutrient Split (Calories)</h4>
          <div style="height: 200px; position: relative;">
            <canvas id="macroDonutChart"></canvas>
          </div>
        </div>
        
        <!-- Target Comparison Bar Chart -->
        <% if (userHasTargets) { %>
        <div class="pita-card bg-light border-0 shadow-none p-3">
          <h4 style="font-size: 13.5px; font-weight: 600; margin-bottom: 12px; text-align: center; color: var(--text);">Recipe Calories vs. Your Daily Target</h4>
          <div style="height: 180px; position: relative;">
            <canvas id="kcalBarChart"></canvas>
          </div>
        </div>
        <% } %>
      </div>
    </div>
  </div>

  <script>
  document.addEventListener('DOMContentLoaded', function() {
      // Macronutrient Split Donut Chart
      const ctxDonut = document.getElementById('macroDonutChart').getContext('2d');
      const proteinKcal = <%= proteinKcal %>;
      const carbKcal = <%= carbKcal %>;
      const fatKcal = <%= fatKcal %>;
      const totalMacroKcal = proteinKcal + carbKcal + fatKcal;

      if (totalMacroKcal > 0) {
          new Chart(ctxDonut, {
              type: 'doughnut',
              data: {
                  labels: ['Protein', 'Carbohydrates', 'Fats'],
                  datasets: [{
                      data: [
                          Math.round(proteinKcal),
                          Math.round(carbKcal),
                          Math.round(fatKcal)
                      ],
                      backgroundColor: ['#0ea5e9', '#f59e0b', '#ef4444'],
                      borderWidth: 1
                  }]
              },
              options: {
                  responsive: true,
                  maintainAspectRatio: false,
                  plugins: {
                      legend: {
                          position: 'bottom',
                          labels: {
                              font: { family: 'Poppins', size: 11 }
                          }
                      },
                      tooltip: {
                          callbacks: {
                              label: function(context) {
                                  const val = context.raw;
                                  const pct = totalMacroKcal > 0 ? Math.round((val / totalMacroKcal) * 100) : 0;
                                  return `${context.label}: ${val} kcal (${pct}%)`;
                              }
                          }
                      }
                  }
              }
          });
      } else {
          ctxDonut.canvas.parentNode.innerHTML = '<div class="text-muted text-center fs-13 py-5">No macronutrient data to plot.</div>';
      }

      <% if (userHasTargets) { %>
      // Calorie Comparison Bar Chart
      const ctxBar = document.getElementById('kcalBarChart').getContext('2d');
      new Chart(ctxBar, {
          type: 'bar',
          data: {
              labels: ['This Recipe', 'Daily Target'],
              datasets: [{
                  label: 'Calories (kcal)',
                  data: [
                      <%= Math.round(energyVal > 0 ? energyVal : (proteinKcal + carbKcal + fatKcal)) %>, 
                      <%= Math.round(userTargetKcal) %>
                  ],
                  backgroundColor: ['#2e7d32', '#9333ea'],
                  borderRadius: 6,
                  barThickness: 32
              }]
          },
          options: {
              responsive: true,
              maintainAspectRatio: false,
              plugins: {
                  legend: { display: false }
              },
              scales: {
                  y: {
                      beginAtZero: true,
                      grid: { color: 'rgba(0,0,0,0.05)' },
                      ticks: { font: { family: 'Poppins', size: 10 } }
                  },
                  x: {
                      grid: { display: false },
                      ticks: { font: { family: 'Poppins', size: 11 } }
                  }
              }
          }
      });
      <% } %>
  });
  </script>
  <% } else { %>
  <div class="pita-card-body">
    <div class="empty-state">
      <div class="empty-state-icon"><i class="bi bi-clipboard2-x"></i></div>
      <h3>No nutrition data available</h3>
      <p>This recipe hasn't been evaluated yet. A nutrition expert will review and enter the nutrient information.</p>
    </div>
  </div>
  <% } %>
</div>
<% } %>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
