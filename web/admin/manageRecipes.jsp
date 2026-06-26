<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, dao.RecipeDAO, model.Recipe, java.util.List"%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equalsIgnoreCase("admin")) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "admin-recipes");
    RecipeDAO recipeDAO = new RecipeDAO();
    List<Recipe> recipes = recipeDAO.getAllRecipes();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Manage Recipes | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/adminNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Recipe Management</h1>
      <p>Review, approve, reject, and delete all recipe submissions across the platform.</p>
    </div>
    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
      <i class="bi bi-arrow-left"></i> Back to Dashboard
    </a>
  </div>
</div>

<div class="table-container">
  <div class="table-toolbar">
    <div class="table-search">
      <i class="bi bi-search search-icon"></i>
      <input type="text" id="recipeSearch" placeholder="Search by name or ID...">
    </div>
    <div class="table-filters">
      <button class="filter-btn active" data-filter="all">All</button>
      <button class="filter-btn" data-filter="pending">Pending</button>
      <button class="filter-btn" data-filter="verified">Verified</button>
      <button class="filter-btn" data-filter="rejected">Rejected</button>
    </div>
  </div>

  <div style="overflow-x:auto;">
    <table class="pita-table" id="recipesTable">
      <thead>
        <tr>
          <th>#</th>
          <th>Recipe Name</th>
          <th>Submitted By</th>
          <th>Status</th>
          <th style="width:280px;">Actions</th>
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
        <tr data-status="<%= status.toLowerCase() %>">
          <td class="text-muted fs-13">#<%= r.getRecipeID() %></td>
          <td class="fw-600"><%= r.getRecipeName() %></td>
          <td><%= r.getUserID() %></td>
          <td><span class="badge <%= badgeClass %>"><%= status %></span></td>
          <td>
            <form action="${pageContext.request.contextPath}/AdminRecipeServlet" method="post" class="d-flex gap-8 flex-wrap">
              <input type="hidden" name="recipeID" value="<%= r.getRecipeID() %>">
              <% if (!"Verified".equals(status)) { %>
              <button type="submit" name="action" value="Approve" class="btn btn-primary btn-sm">
                <i class="bi bi-check-lg"></i> Approve
              </button>
              <% } %>
              <% if (!"Rejected".equals(status)) { %>
              <button type="submit" name="action" value="Reject" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-x-lg"></i> Reject
              </button>
              <% } %>
              <button type="submit" name="action" value="Delete"
                      class="btn btn-sm btn-outline-danger"
                      onclick="return confirm('Delete this recipe permanently?')">
                <i class="bi bi-trash"></i>
              </button>
            </form>
          </td>
        </tr>
        <%
                }
            } else {
        %>
        <tr>
          <td colspan="5">
            <div class="empty-state">
              <div class="empty-state-icon"><i class="bi bi-journal-x"></i></div>
              <h3>No recipes found</h3>
              <p>Recipe submissions will appear here once users start creating them.</p>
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
document.getElementById('recipeSearch').addEventListener('input', filterTable);
document.querySelectorAll('.filter-btn').forEach(btn => {
  btn.addEventListener('click', function() {
    document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
    this.classList.add('active');
    filterTable();
  });
});

function filterTable() {
  const query = document.getElementById('recipeSearch').value.toLowerCase();
  const activeFilter = document.querySelector('.filter-btn.active').dataset.filter;
  document.querySelectorAll('#recipesTable tbody tr').forEach(row => {
    const text = row.textContent.toLowerCase();
    const status = (row.dataset.status || '').toLowerCase();
    const matchesSearch = text.includes(query);
    const matchesFilter = activeFilter === 'all' || status === activeFilter;
    row.style.display = matchesSearch && matchesFilter ? '' : 'none';
  });
}
</script>
</body>
</html>
