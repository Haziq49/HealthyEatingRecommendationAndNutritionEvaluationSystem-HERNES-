<%-- User Dashboard --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, dao.RecommendationDAO, dao.RecommendationPreferenceDAO, model.RecommendationPreference, model.Recipe, java.util.List"%>

<%
    request.setAttribute("activePage", "home");
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    RecommendationPreferenceDAO prefDAO = new RecommendationPreferenceDAO();
    RecommendationPreference preference = prefDAO.getPreferencesByUserID(user.getUserID());
    RecommendationDAO recDAO = new RecommendationDAO();
    List<Recipe> recommendations = null;
    if (preference != null) {
        recommendations = recDAO.getRecommendedRecipes(user.getUserID());
        if (recommendations != null && recommendations.size() > 5) {
            recommendations = recommendations.subList(0, 5);
        }
    }

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        String first = parts[0].substring(0, 1).toUpperCase();
        String second = (parts.length > 1) ? parts[1].substring(0, 1).toUpperCase() : "";
        initials = first + second;
    }

    // Daily Calories/Macronutrients target computations
    double targetKcal = 0.0;
    double proteinTarget = 0.0;
    double carbTarget = 0.0;
    double fatTarget = 0.0;
    boolean hasDemographics = false;

    if (preference != null) {
        int age = preference.getAge();
        double height = preference.getHeight();
        double weight = preference.getWeight();
        String gender = preference.getGender();
        String al = preference.getActivityLevel() != null ? preference.getActivityLevel() : "";
        String dg = preference.getDietaryGoal() != null ? preference.getDietaryGoal() : "";

        hasDemographics = age > 0 && height > 0 && weight > 0 && gender != null && !gender.isEmpty();
        if (hasDemographics) {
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
                targetKcal = tdee - 500;
                carbTarget = (targetKcal * 0.40) / 4;
                proteinTarget = (targetKcal * 0.30) / 4;
                fatTarget = (targetKcal * 0.30) / 9;
            } else if ("Muscle Gain".equalsIgnoreCase(dg)) {
                targetKcal = tdee + 300;
                carbTarget = (targetKcal * 0.45) / 4;
                proteinTarget = (targetKcal * 0.30) / 4;
                fatTarget = (targetKcal * 0.25) / 9;
            } else {
                targetKcal = tdee;
                carbTarget = (targetKcal * 0.50) / 4;
                proteinTarget = (targetKcal * 0.20) / 4;
                fatTarget = (targetKcal * 0.30) / 9;
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>HERNES Dashboard</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<!-- Hero Banner -->
<div class="pita-hero">
  <p class="welcome">🍃 Welcome back, <%= user.getUserName() %>!</p>
  <h2>Healthy Eating Recommendation &amp; Nutrition Evaluation</h2>
  <p class="desc">Find personalized meal recommendations tailored to your health goals and dietary preferences.</p>

  <div style="margin-top:20px;display:flex;gap:10px;flex-wrap:wrap;">
    <a href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes" class="btn" style="background:rgba(255,255,255,0.2);color:#fff;border:1.5px solid rgba(255,255,255,0.4);">
      <i class="bi bi-journal-richtext"></i> My Recipes
    </a>
    <a href="${pageContext.request.contextPath}/NutritionServlet?action=home" class="btn" style="background:rgba(255,255,255,0.2);color:#fff;border:1.5px solid rgba(255,255,255,0.4);">
      <i class="bi bi-bar-chart-line"></i> Evaluate Nutrition
    </a>
    <a href="${pageContext.request.contextPath}/RecommendationServlet" class="btn" style="background:#fff;color:var(--primary);">
      <i class="bi bi-stars"></i> All Recommendations
    </a>
  </div>
</div>

<!-- Daily Target Targets KPI row -->
<% if (hasDemographics) { %>
<div class="stat-cards" style="margin-bottom: 24px;">
  <div class="stat-card">
    <div class="stat-card-icon green"><i class="bi bi-fire"></i></div>
    <h3><%= String.format("%.0f", targetKcal) %> <span style="font-size: 14px; font-weight: 500; color: var(--text-muted);">kcal</span></h3>
    <p class="label">Daily Calorie Target</p>
    <span class="trend trend-up"><i class="bi bi-bullseye"></i> <%= preference.getDietaryGoal() %></span>
  </div>
  <div class="stat-card">
    <div class="stat-card-icon blue"><i class="bi bi-egg-fried"></i></div>
    <h3><%= String.format("%.0f", proteinTarget) %> <span style="font-size: 14px; font-weight: 500; color: var(--text-muted);">g</span></h3>
    <p class="label">Target Protein</p>
    <span class="trend trend-flat">30% of energy</span>
  </div>
  <div class="stat-card">
    <div class="stat-card-icon amber"><i class="bi bi-cup-hot"></i></div>
    <h3><%= String.format("%.0f", carbTarget) %> <span style="font-size: 14px; font-weight: 500; color: var(--text-muted);">g</span></h3>
    <p class="label">Target Carbohydrates</p>
    <span class="trend trend-flat">40-50% of energy</span>
  </div>
  <div class="stat-card">
    <div class="stat-card-icon red"><i class="bi bi-droplet"></i></div>
    <h3><%= String.format("%.0f", fatTarget) %> <span style="font-size: 14px; font-weight: 500; color: var(--text-muted);">g</span></h3>
    <p class="label">Target Fats</p>
    <span class="trend trend-flat">25-30% of energy</span>
  </div>
</div>
<% } %>

<!-- Recommended Section -->
<div class="pita-card">
  <div class="pita-card-header">
    <div>
      <h3><i class="bi bi-stars text-warning me-2"></i>Recommended For You</h3>
      <p>Based on your dietary goals and food preferences.</p>
    </div>
    <a href="${pageContext.request.contextPath}/RecommendationServlet" class="btn btn-secondary">
      <i class="bi bi-grid-3x3"></i> View All
    </a>
  </div>

  <% if (preference == null) { %>
  <div class="pita-card-body">
    <div class="empty-state">
      <div class="empty-state-icon"><i class="bi bi-person-gear"></i></div>
      <h3>No preferences saved yet</h3>
      <p>Set up your dietary profile so we can recommend the best recipes for you.</p>
      <a class="btn btn-primary" href="${pageContext.request.contextPath}/user/profileUser.jsp">
        <i class="bi bi-arrow-right"></i> Set Up Profile
      </a>
    </div>
  </div>
  <% } else if (recommendations != null && !recommendations.isEmpty()) { %>
  <div style="overflow-x:auto;">
    <table class="pita-table">
      <thead>
        <tr>
          <th>Match</th>
          <th>Recipe Name</th>
          <th>Dietary Goal</th>
          <th>Cuisine</th>
          <th style="width:120px;">Action</th>
        </tr>
      </thead>
      <tbody>
        <% for (Recipe r : recommendations) { %>
        <tr>
          <td>
            <span class="badge badge-success">
              <i class="bi bi-star-fill"></i> <%= r.getMatchScore() %>
            </span>
          </td>
          <td class="fw-600"><%= r.getRecipeName() %></td>
          <td><%= r.getDietaryGoal() == null || r.getDietaryGoal().isEmpty() ? "—" : r.getDietaryGoal() %></td>
          <td><%= r.getPreferredCuisine() == null || r.getPreferredCuisine().isEmpty() ? "—" : r.getPreferredCuisine() %></td>
          <td>
            <a class="btn btn-primary btn-sm"
               href="${pageContext.request.contextPath}/RecipeServlet?action=viewRecipeDetail&recipeID=<%= r.getRecipeID() %>">
              <i class="bi bi-eye"></i> View
            </a>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
  </div>
  <% } else { %>
  <div class="pita-card-body">
    <div class="empty-state">
      <div class="empty-state-icon"><i class="bi bi-search"></i></div>
      <h3>No matches found yet</h3>
      <p>We couldn't find recipes matching your exact profile. Try adjusting your preferences.</p>
      <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/profileUser.jsp">
        <i class="bi bi-sliders"></i> Adjust Preferences
      </a>
    </div>
  </div>
  <% } %>
</div>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
