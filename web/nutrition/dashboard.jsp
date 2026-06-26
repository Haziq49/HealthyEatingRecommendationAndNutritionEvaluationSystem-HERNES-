<%-- Nutrition Expert Dashboard --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User"%>
<%@page import="dao.NutritionExpertDAO"%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equalsIgnoreCase("nutrition_expert")) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    NutritionExpertDAO dao = new NutritionExpertDAO();
    int pendingRecipes  = dao.getPendingRecipesCount();
    int verifiedRecipes = dao.getVerifiedRecipesCount();
    int totalNutrients  = dao.getTotalNutrients();

    request.setAttribute("activePage", "nutrition-dashboard");
    String displayName = user.getUserName() == null || user.getUserName().trim().isEmpty()
            ? "Nutrition Expert" : user.getUserName();
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Nutrition Expert Dashboard | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/nutritionNavbar.jspf" %>

<!-- Hero -->
<div class="pita-hero">
  <p class="welcome">👋 Welcome back, <%= displayName %>!</p>
  <h2>Nutrition Expert Dashboard</h2>
  <p class="desc">Verify recipe submissions and maintain accurate nutrient data for better user recommendations.</p>
  <div style="margin-top:20px;display:flex;gap:10px;flex-wrap:wrap;">
    <a href="${pageContext.request.contextPath}/VerifyRecipeServlet" class="btn" style="background:#fff;color:var(--primary);">
      <i class="bi bi-patch-check-fill"></i> Verify Recipes
      <% if (pendingRecipes > 0) { %>
      <span style="background:var(--warning);color:#fff;border-radius:999px;padding:1px 7px;font-size:11px;margin-left:4px;"><%= pendingRecipes %></span>
      <% } %>
    </a>
    <a href="${pageContext.request.contextPath}/ManageNutrientsServlet" class="btn" style="background:rgba(255,255,255,0.2);color:#fff;border:1.5px solid rgba(255,255,255,0.4);">
      <i class="bi bi-table"></i> Manage Nutrients
    </a>
  </div>
</div>

<!-- KPI Cards -->
<div class="stat-cards">
  <div class="stat-card">
    <div class="stat-card-icon amber"><i class="bi bi-hourglass-split"></i></div>
    <h3><%= pendingRecipes %></h3>
    <p class="label">Pending Verification</p>
    <span class="trend <%= pendingRecipes > 0 ? "trend-down" : "trend-up" %>">
      <i class="bi bi-<%= pendingRecipes > 0 ? "exclamation-circle" : "check-circle" %>"></i>
      <%= pendingRecipes > 0 ? "Needs your review" : "All clear!" %>
    </span>
  </div>

  <div class="stat-card">
    <div class="stat-card-icon green"><i class="bi bi-patch-check-fill"></i></div>
    <h3><%= verifiedRecipes %></h3>
    <p class="label">Verified Recipes</p>
    <span class="trend trend-up"><i class="bi bi-check-circle"></i> Approved for users</span>
  </div>

  <div class="stat-card">
    <div class="stat-card-icon blue"><i class="bi bi-table"></i></div>
    <h3><%= totalNutrients %></h3>
    <p class="label">Nutrient Records</p>
    <span class="trend trend-flat"><i class="bi bi-info-circle"></i> In database</span>
  </div>
</div>

<!-- Quick Actions -->
<div class="pita-card">
  <div class="pita-card-header">
    <h3><i class="bi bi-lightning-charge-fill text-warning me-2"></i>Nutrition Review Tasks</h3>
    <p>Quick shortcuts for your daily expert tasks</p>
  </div>
  <div style="overflow-x:auto;">
    <table class="pita-table">
      <thead>
        <tr>
          <th>Task</th>
          <th>Description</th>
          <th>Status</th>
          <th style="width:160px;">Action</th>
        </tr>
      </thead>
      <tbody>
        <tr>
          <td class="fw-600"><i class="bi bi-patch-check me-2 text-primary"></i>Recipe Verification</td>
          <td class="text-muted fs-13">Review recipes submitted for nutrition suitability.</td>
          <td>
            <span class="badge <%= pendingRecipes > 0 ? "badge-warning" : "badge-success" %>">
              <%= pendingRecipes > 0 ? pendingRecipes + " Pending" : "All Clear" %>
            </span>
          </td>
          <td>
            <a class="btn btn-primary btn-sm" href="${pageContext.request.contextPath}/VerifyRecipeServlet">
              <i class="bi bi-arrow-right"></i> Open
            </a>
          </td>
        </tr>
        <tr>
          <td class="fw-600"><i class="bi bi-table me-2 text-primary"></i>Recipe Nutrients</td>
          <td class="text-muted fs-13">View and manage nutrient totals calculated from ingredient data.</td>
          <td>
            <span class="badge badge-info"><%= totalNutrients %> Records</span>
          </td>
          <td>
            <a class="btn btn-secondary btn-sm" href="${pageContext.request.contextPath}/ManageNutrientsServlet">
              <i class="bi bi-arrow-right"></i> Open
            </a>
          </td>
        </tr>
        <tr>
          <td class="fw-600"><i class="bi bi-list-columns-reverse me-2 text-primary"></i>Ingredient Nutrients</td>
          <td class="text-muted fs-13">View per-100g nutrient values for individual ingredients.</td>
          <td>
            <span class="badge badge-secondary">Ongoing</span>
          </td>
          <td>
            <a class="btn btn-secondary btn-sm" href="${pageContext.request.contextPath}/ManageIngredientNutrientsServlet">
              <i class="bi bi-arrow-right"></i> Open
            </a>
          </td>
        </tr>
        <tr>
          <td class="fw-600"><i class="bi bi-check-all me-2 text-primary"></i>Verified Recipes</td>
          <td class="text-muted fs-13">Monitor all approved recipes available to users.</td>
          <td>
            <span class="badge badge-success"><%= verifiedRecipes %> Verified</span>
          </td>
          <td>
            <a class="btn btn-secondary btn-sm" href="${pageContext.request.contextPath}/VerifyRecipeServlet">
              <i class="bi bi-arrow-right"></i> View
            </a>
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</div>

<!-- External References -->
<div class="pita-card mt-24">
  <div class="pita-card-header">
    <h3><i class="bi bi-journal-bookmark-fill text-primary me-2"></i>External References</h3>
    <p>Official resources and food composition databases for nutrition validation</p>
  </div>
  <div class="pita-card-body">
    <div style="display:flex;gap:16px;flex-wrap:wrap;">
      <div style="flex:1;min-width:280px;border:1.5px solid var(--border);border-radius:var(--radius-md);padding:16px;background:var(--surface-2);display:flex;align-items:center;justify-content:space-between;gap:12px;">
        <div style="display:flex;align-items:center;gap:12px;">
          <div class="stat-card-icon green" style="width:40px;height:40px;margin-bottom:0;font-size:18px;flex-shrink:0;">
            <i class="bi bi-database-fill"></i>
          </div>
          <div>
            <div class="fw-600" style="font-size:14px;color:var(--text);">MyFCD Database</div>
            <div class="text-muted" style="font-size:11px;">Malaysian Food Composition Database (MOH)</div>
          </div>
        </div>
        <a href="https://myfcd.moh.gov.my/" target="_blank" rel="noopener noreferrer" class="btn btn-primary btn-sm">
          <i class="bi bi-box-arrow-up-right"></i> Open MyFCD
        </a>
      </div>
    </div>
  </div>
</div>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
