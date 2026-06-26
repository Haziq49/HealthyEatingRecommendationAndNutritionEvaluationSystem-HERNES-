<%-- Admin Dashboard --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, dao.AdminDashboardDAO, dao.RecipeDAO, model.Recipe, java.util.List"%>

<%
    AdminDashboardDAO dashboardDAO = new AdminDashboardDAO();
    RecipeDAO recipeDAO = new RecipeDAO();
    List<Recipe> allRecipes = recipeDAO.getAllRecipes();
    List<Recipe> recentRecipes = allRecipes.size() > 5 ? allRecipes.subList(0, 5) : allRecipes;

    int totalUsers    = dashboardDAO.getTotalUsers();
    int totalRecipes  = dashboardDAO.getTotalRecipes();
    int pendingRecipes = dashboardDAO.getPendingRecipes();
    int totalExperts  = dashboardDAO.getTotalExperts();
%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equalsIgnoreCase("admin")) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "admin-dashboard");
    String displayName = user.getUserName() == null || user.getUserName().trim().isEmpty()
            ? "Admin" : user.getUserName();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Admin Dashboard | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/adminNavbar.jspf" %>

<!-- ===== PAGE CONTENT ===== -->
<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Admin Dashboard</h1>
      <p>Welcome back, <strong><%= displayName %></strong>. Here's what's happening today.</p>
    </div>
  </div>
</div>

<!-- KPI Cards -->
<div class="stat-cards">
  <div class="stat-card">
    <div class="stat-card-icon blue"><i class="bi bi-people-fill"></i></div>
    <h3><%= totalUsers %></h3>
    <p class="label">Total Users</p>
    <span class="trend trend-up"><i class="bi bi-arrow-up-short"></i> Registered accounts</span>
  </div>

  <div class="stat-card">
    <div class="stat-card-icon green"><i class="bi bi-journal-richtext"></i></div>
    <h3><%= totalRecipes %></h3>
    <p class="label">Total Recipes</p>
    <span class="trend trend-flat"><i class="bi bi-dash"></i> Available records</span>
  </div>

  <div class="stat-card">
    <div class="stat-card-icon amber"><i class="bi bi-hourglass-split"></i></div>
    <h3><%= pendingRecipes %></h3>
    <p class="label">Pending Verification</p>
    <span class="trend trend-down"><i class="bi bi-exclamation-circle"></i> Needs review</span>
  </div>

  <div class="stat-card">
    <div class="stat-card-icon teal"><i class="bi bi-person-badge-fill"></i></div>
    <h3><%= totalExperts %></h3>
    <p class="label">Nutrition Experts</p>
    <span class="trend trend-flat"><i class="bi bi-dash"></i> Expert accounts</span>
  </div>
</div>

<!-- Recent Recipes Table -->
<div class="table-container">
  <div class="table-toolbar">
    <div>
      <div class="fw-600" style="font-size:15px;">Recent Recipe Submissions</div>
      <div class="text-muted" style="font-size:13px;">Review and manage the latest activity</div>
    </div>
    <div class="d-flex gap-8 flex-wrap">
      <a class="btn btn-secondary" href="${pageContext.request.contextPath}/admin/manageRecipes.jsp">
        <i class="bi bi-grid-3x3"></i> All Recipes
      </a>
      <a class="btn btn-primary" href="${pageContext.request.contextPath}/admin/manageUsers.jsp">
        <i class="bi bi-people"></i> Manage Users
      </a>
    </div>
  </div>

  <div style="overflow-x:auto;">
    <table class="pita-table">
      <thead>
        <tr>
          <th>#</th>
          <th>Recipe Name</th>
          <th>Submitted By</th>
          <th>Status</th>
          <th style="width:260px;">Actions</th>
        </tr>
      </thead>
      <tbody>
        <%
            if (recentRecipes != null && !recentRecipes.isEmpty()) {
                for (Recipe r : recentRecipes) {
                    String status = r.getVerificationStatus() == null || r.getVerificationStatus().isEmpty()
                            ? "Pending" : r.getVerificationStatus();
                    String badgeClass = "Verified".equals(status) ? "badge-success"
                            : "Rejected".equals(status) ? "badge-danger" : "badge-warning";
        %>
        <tr>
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
              <h3>No recent submissions</h3>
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
</body>
</html>
