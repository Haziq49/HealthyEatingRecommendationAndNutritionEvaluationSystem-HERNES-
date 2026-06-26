<%-- Recommendations --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Recipe, model.RecommendationPreference, model.User" %>

<%!
    private String safe(String value) {
        if (value == null || value.trim().isEmpty()) return "—";
        return value.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;").replace(">", "&gt;");
    }
%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

    RecommendationPreference preference = (RecommendationPreference) request.getAttribute("preference");
    List<Recipe> recommendations = (List<Recipe>) request.getAttribute("recommendations");
    if (recommendations == null) recommendations = java.util.Collections.emptyList();

    request.setAttribute("activePage", "recommendations");

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        initials = parts[0].substring(0, 1).toUpperCase() + (parts.length > 1 ? parts[1].substring(0, 1).toUpperCase() : "");
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Recommendations | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Recipe Recommendations</h1>
      <p>Personalized recipes matched to your dietary goals, preferences, cuisine, and meal type.</p>
    </div>
    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/profileUser.jsp">
      <i class="bi bi-sliders"></i> Edit Preferences
    </a>
  </div>
</div>

<% if (preference == null) { %>
<!-- No preferences state -->
<div class="pita-card">
  <div class="pita-card-body">
    <div class="empty-state">
      <div class="empty-state-icon"><i class="bi bi-person-gear"></i></div>
      <h3>No preferences saved yet</h3>
      <p>Set up your dietary profile so HERNES can recommend the best recipes for you.</p>
      <a class="btn btn-primary" href="${pageContext.request.contextPath}/user/profileUser.jsp">
        <i class="bi bi-arrow-right"></i> Set Up Profile
      </a>
    </div>
  </div>
</div>
<% } else { %>

<!-- Preference Overview Cards -->
<div class="stat-cards" style="grid-template-columns:repeat(auto-fit,minmax(160px,1fr));margin-bottom:20px;">
  <div class="stat-card" style="padding:14px;">
    <div class="stat-card-icon green" style="width:36px;height:36px;font-size:16px;margin-bottom:10px;"><i class="bi bi-bullseye"></i></div>
    <div class="text-muted fs-13">Dietary Goal</div>
    <div class="fw-600" style="margin-top:4px;"><%= safe(preference.getDietaryGoal()) %></div>
  </div>
  <div class="stat-card" style="padding:14px;">
    <div class="stat-card-icon blue" style="width:36px;height:36px;font-size:16px;margin-bottom:10px;"><i class="bi bi-heart-pulse"></i></div>
    <div class="text-muted fs-13">Food Preference</div>
    <div class="fw-600" style="margin-top:4px;"><%= safe(preference.getPreferenceType()) %></div>
  </div>
  <div class="stat-card" style="padding:14px;">
    <div class="stat-card-icon teal" style="width:36px;height:36px;font-size:16px;margin-bottom:10px;"><i class="bi bi-globe"></i></div>
    <div class="text-muted fs-13">Cuisine</div>
    <div class="fw-600" style="margin-top:4px;"><%= safe(preference.getPreferredCuisine()) %></div>
  </div>
  <div class="stat-card" style="padding:14px;">
    <div class="stat-card-icon amber" style="width:36px;height:36px;font-size:16px;margin-bottom:10px;"><i class="bi bi-clock"></i></div>
    <div class="text-muted fs-13">Meal Type</div>
    <div class="fw-600" style="margin-top:4px;"><%= safe(preference.getMealType()) %></div>
  </div>
</div>

<!-- Recommendations Table -->
<div class="table-container">
  <div class="table-toolbar">
    <div>
      <div class="fw-600" style="font-size:15px;"><i class="bi bi-stars text-warning me-1"></i> Recommended Recipes</div>
      <div class="text-muted fs-13"><%= recommendations.size() %> match<%= recommendations.size() == 1 ? "" : "es" %> found</div>
    </div>
    <div class="table-search">
      <i class="bi bi-search search-icon"></i>
      <input type="text" id="recSearch" placeholder="Search recommendations...">
    </div>
  </div>

  <div style="overflow-x:auto;">
    <% if (!recommendations.isEmpty()) { %>
    <table class="pita-table" id="recTable">
      <thead>
        <tr>
          <th style="width:100px;">Match</th>
          <th>Recipe Name</th>
          <th>Goal</th>
          <th>Preference</th>
          <th>Cuisine</th>
          <th>Meal</th>
          <th style="width:180px;">Actions</th>
        </tr>
      </thead>
      <tbody>
        <% for (Recipe recipe : recommendations) { %>
        <tr>
          <td>
            <span class="badge badge-success">
              <i class="bi bi-star-fill"></i> <%= recipe.getMatchScore() %>
            </span>
          </td>
          <td class="fw-600"><%= safe(recipe.getRecipeName()) %></td>
          <td class="text-muted fs-13"><%= safe(recipe.getDietaryGoal()) %></td>
          <td class="text-muted fs-13"><%= safe(recipe.getPreferenceType()) %></td>
          <td class="text-muted fs-13"><%= safe(recipe.getPreferredCuisine()) %></td>
          <td class="text-muted fs-13"><%= safe(recipe.getMealType()) %></td>
          <td>
            <div class="d-flex gap-8 flex-wrap">
              <a class="btn btn-primary btn-sm"
                 href="${pageContext.request.contextPath}/RecipeServlet?action=viewRecipeDetail&recipeID=<%= recipe.getRecipeID() %>">
                <i class="bi bi-eye"></i> View
              </a>
              <a class="btn btn-secondary btn-sm"
                 href="${pageContext.request.contextPath}/NutritionServlet?action=evaluate&recipeID=<%= recipe.getRecipeID() %>">
                <i class="bi bi-bar-chart-line"></i>
              </a>
            </div>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
    <% } else { %>
    <div class="empty-state">
      <div class="empty-state-icon"><i class="bi bi-search"></i></div>
      <h3>No recipes matched yet</h3>
      <p>No recipe currently matches your dietary profile. Try adjusting your preferences or check back later.</p>
      <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/profileUser.jsp">
        <i class="bi bi-sliders"></i> Adjust Preferences
      </a>
    </div>
    <% } %>
  </div>
</div>

<% } %>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
const searchEl = document.getElementById('recSearch');
if (searchEl) {
  searchEl.addEventListener('input', function() {
    const q = this.value.toLowerCase();
    document.querySelectorAll('#recTable tbody tr').forEach(row => {
      row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
  });
}
</script>
</body>
</html>
