<%-- Recipe List --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*,model.Recipe, model.User" %>

<%
    List<Recipe> recipes = (List<Recipe>) request.getAttribute("recipes");
    if (recipes == null) recipes = java.util.Collections.emptyList();
    request.setAttribute("activePage", "recipes");

    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        String first = parts[0].substring(0, 1).toUpperCase();
        String second = (parts.length > 1) ? parts[1].substring(0, 1).toUpperCase() : "";
        initials = first + second;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My Recipes | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>My Recipes</h1>
      <p>You have <strong><%= recipes.size() %></strong> recipe<%= recipes.size() == 1 ? "" : "s" %> in your collection.</p>
    </div>
    <a class="btn btn-primary" href="${pageContext.request.contextPath}/RecipeServlet?action=addRecipePage">
      <i class="bi bi-plus-lg"></i> Add Recipe
    </a>
  </div>
</div>

<div class="table-container">
  <div class="table-toolbar">
    <div class="table-search">
      <i class="bi bi-search search-icon"></i>
      <input type="text" id="recipeSearch" placeholder="Search your recipes...">
    </div>
    <div class="d-flex gap-8 align-items-center">
      <span class="text-muted fs-13"><%= recipes.size() %> total</span>
    </div>
  </div>

  <div style="overflow-x:auto;">
    <table class="pita-table" id="recipeTable">
      <thead>
        <tr>
          <th>Recipe Name</th>
          <th>Meal Type</th>
          <th>Dietary Goal</th>
          <th>Status</th>
          <th style="width:200px;">Actions</th>
        </tr>
      </thead>
      <tbody>
        <%
            if (recipes != null && !recipes.isEmpty()) {
                for (Recipe r : recipes) {
                    String status = r.getVerificationStatus() == null || r.getVerificationStatus().isEmpty()
                            ? "Pending" : r.getVerificationStatus();
                    String badgeClass = "Verified".equals(status) ? "badge-success"
                            : "Rejected".equals(status) ? "badge-danger" : "badge-warning";
        %>
        <tr>
          <td class="fw-600">
            <%= r.getRecipeName() %>
            <% if ("Rejected".equals(status) && r.getVerificationFeedback() != null && !r.getVerificationFeedback().trim().isEmpty()) { %>
            <div class="text-danger fs-11 mt-4 fw-normal" style="font-size: 11.5px;">
              <i class="bi bi-exclamation-circle-fill"></i> Reason: <%= r.getVerificationFeedback() %>
            </div>
            <% } %>
          </td>
          <td class="text-muted fs-13"><%= r.getMealType() != null && !r.getMealType().isEmpty() ? r.getMealType() : "—" %></td>
          <td class="text-muted fs-13"><%= r.getDietaryGoal() != null && !r.getDietaryGoal().isEmpty() ? r.getDietaryGoal() : "—" %></td>
          <td><span class="badge <%= badgeClass %>"><%= status %></span></td>
          <td>
            <div class="d-flex gap-8 align-items-center">
              <a class="btn btn-primary btn-sm"
                 href="${pageContext.request.contextPath}/RecipeServlet?action=viewRecipeDetail&recipeID=<%= r.getRecipeID() %>">
                <i class="bi bi-eye"></i> View
              </a>
              <a class="btn btn-outline-secondary btn-sm"
                 href="${pageContext.request.contextPath}/RecipeServlet?action=editRecipePage&recipeID=<%= r.getRecipeID() %>">
                <i class="bi bi-pencil"></i>
              </a>
              <form action="${pageContext.request.contextPath}/RecipeServlet" method="post" class="inline-form">
                <input type="hidden" name="action" value="deleteRecipe">
                <input type="hidden" name="recipeID" value="<%= r.getRecipeID() %>">
                <button class="btn btn-sm btn-outline-danger" type="submit"
                        onclick="return confirm('Delete this recipe?')">
                  <i class="bi bi-trash"></i>
                </button>
              </form>
            </div>
          </td>
        </tr>
        <%
                }
            } else {
        %>
        <tr>
          <td colspan="5">
            <div class="empty-state">
              <div class="empty-state-icon"><i class="bi bi-journal-plus"></i></div>
              <h3>No recipes yet</h3>
              <p>Start building your recipe collection by adding your first recipe.</p>
              <a class="btn btn-primary" href="${pageContext.request.contextPath}/RecipeServlet?action=addRecipePage">
                <i class="bi bi-plus-lg"></i> Add Your First Recipe
              </a>
            </div>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
  </div>
</div>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
document.getElementById('recipeSearch').addEventListener('input', function() {
  const q = this.value.toLowerCase();
  document.querySelectorAll('#recipeTable tbody tr').forEach(row => {
    row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
  });
});
</script>
</body>
</html>
