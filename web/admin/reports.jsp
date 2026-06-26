<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, dao.AdminDashboardDAO"%>

<%
    User sessionUser = (User) session.getAttribute("user");
    if (sessionUser == null || !sessionUser.getRole().equalsIgnoreCase("admin")) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "admin-reports");

    AdminDashboardDAO dao = new AdminDashboardDAO();
    int totalRecipes   = dao.getTotalRecipes();
    int verifiedRecipes = dao.getRecipesByStatus("Verified");
    int pendingRecipes  = dao.getRecipesByStatus("Pending");
    int rejectedRecipes = dao.getRecipesByStatus("Rejected");
    int totalUsers     = dao.getTotalUsers();
    int adminUsers     = dao.getUsersByRole("admin");
    int expertUsers    = dao.getUsersByRole("nutrition_expert");
    int normalUsers    = totalUsers - adminUsers - expertUsers;
    int totalIngredients = dao.getTotalIngredients();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Platform Reports | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/adminNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Platform Reports</h1>
      <p>A complete overview of recipes, users, and nutrition data across the HERNES system.</p>
    </div>
    <button onclick="window.print()" class="btn btn-outline-secondary">
      <i class="bi bi-printer"></i> Print Report
    </button>
  </div>
</div>

<!-- Recipe Stats Section -->
<div class="pita-card mb-24">
  <div class="pita-card-header">
    <div>
      <h3><i class="bi bi-journal-richtext text-primary me-2"></i>Recipe Submissions</h3>
      <p>Breakdown of all recipe records by verification status</p>
    </div>
  </div>
  <div class="pita-card-body">
    <div class="stat-cards" style="margin-bottom:0;">
      <div class="stat-card">
        <div class="stat-card-icon blue"><i class="bi bi-journal-richtext"></i></div>
        <h3><%= totalRecipes %></h3>
        <p class="label">Total Recipes</p>
      </div>
      <div class="stat-card">
        <div class="stat-card-icon green"><i class="bi bi-patch-check-fill"></i></div>
        <h3><%= verifiedRecipes %></h3>
        <p class="label">Verified</p>
        <% if (totalRecipes > 0) { %>
        <span class="trend trend-up"><%= Math.round((double)verifiedRecipes/totalRecipes*100) %>% of total</span>
        <% } %>
      </div>
      <div class="stat-card">
        <div class="stat-card-icon amber"><i class="bi bi-hourglass-split"></i></div>
        <h3><%= pendingRecipes %></h3>
        <p class="label">Pending</p>
        <% if (totalRecipes > 0) { %>
        <span class="trend trend-flat"><%= Math.round((double)pendingRecipes/totalRecipes*100) %>% of total</span>
        <% } %>
      </div>
      <div class="stat-card">
        <div class="stat-card-icon red"><i class="bi bi-x-circle-fill"></i></div>
        <h3><%= rejectedRecipes %></h3>
        <p class="label">Rejected</p>
        <% if (totalRecipes > 0) { %>
        <span class="trend trend-down"><%= Math.round((double)rejectedRecipes/totalRecipes*100) %>% of total</span>
        <% } %>
      </div>
    </div>

    <!-- Progress bars -->
    <% if (totalRecipes > 0) { %>
    <div class="mt-24">
      <div class="mb-8 d-flex justify-content-between">
        <span class="fs-13 fw-600">Verification Progress</span>
        <span class="fs-13 text-muted"><%= verifiedRecipes %> of <%= totalRecipes %> verified</span>
      </div>
      <div style="height:10px;background:var(--bg);border-radius:var(--radius-pill);overflow:hidden;">
        <div style="width:<%= Math.round((double)verifiedRecipes/totalRecipes*100) %>%;height:100%;background:var(--primary);border-radius:var(--radius-pill);"></div>
      </div>
    </div>
    <% } %>
  </div>
</div>

<!-- User Stats Section -->
<div class="pita-card mb-24">
  <div class="pita-card-header">
    <div>
      <h3><i class="bi bi-people-fill text-primary me-2"></i>User Accounts</h3>
      <p>Distribution of user roles in the system</p>
    </div>
  </div>
  <div class="pita-card-body">
    <div class="stat-cards" style="margin-bottom:0;">
      <div class="stat-card">
        <div class="stat-card-icon blue"><i class="bi bi-people-fill"></i></div>
        <h3><%= totalUsers %></h3>
        <p class="label">Total Users</p>
      </div>
      <div class="stat-card">
        <div class="stat-card-icon green"><i class="bi bi-person-fill"></i></div>
        <h3><%= normalUsers %></h3>
        <p class="label">Regular Users</p>
      </div>
      <div class="stat-card">
        <div class="stat-card-icon teal"><i class="bi bi-person-badge-fill"></i></div>
        <h3><%= expertUsers %></h3>
        <p class="label">Nutrition Experts</p>
      </div>
      <div class="stat-card">
        <div class="stat-card-icon purple"><i class="bi bi-shield-fill"></i></div>
        <h3><%= adminUsers %></h3>
        <p class="label">Administrators</p>
      </div>
    </div>
  </div>
</div>

<!-- Nutrition DB Section -->
<div class="pita-card">
  <div class="pita-card-header">
    <div>
      <h3><i class="bi bi-bar-chart-fill text-primary me-2"></i>Nutrition Database</h3>
      <p>Summary of ingredient and nutrient data available for recipe evaluation</p>
    </div>
  </div>
  <div class="pita-card-body">
    <div class="stat-cards" style="margin-bottom:0;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));">
      <div class="stat-card">
        <div class="stat-card-icon green"><i class="bi bi-basket-fill"></i></div>
        <h3><%= totalIngredients %></h3>
        <p class="label">Registered Ingredients</p>
        <span class="trend trend-flat"><i class="bi bi-info-circle"></i> With nutrient data</span>
      </div>
    </div>
  </div>
</div>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
