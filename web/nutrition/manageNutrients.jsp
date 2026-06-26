<%-- Manage Nutrients --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Recipe"%>
<%@page import="model.RecipeNutrient"%>
<%@page import="model.User"%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"nutrition_expert".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "nutrition-nutrients");

    String displayName = user.getUserName() == null || user.getUserName().trim().isEmpty()
            ? "Nutrition Expert" : user.getUserName();
%>

<%
    List<Recipe> recipes = (List<Recipe>) request.getAttribute("recipes");
    List<RecipeNutrient> nutrients = (List<RecipeNutrient>) request.getAttribute("nutrients");
    Integer selectedRecipeID = (Integer) request.getAttribute("selectedRecipeID");
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Recipe Nutrients | HERNES</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    </head>
    <body>

        <%@ include file="includes/nutritionNavbar.jspf" %>

        <div class="page-header">
            <div class="page-header-row">
                <div>
                    <h1>Recipe Nutrient Review</h1>
                    <p>Review automatically calculated nutrient totals before recipe verification.</p>
                </div>
                <a class="btn btn-secondary" href="${pageContext.request.contextPath}/nutrition/dashboard.jsp">
                    <i class="bi bi-arrow-left"></i> Back to Dashboard
                </a>
            </div>
        </div>

        <!-- Tabs -->
        <div class="pita-tabs">
            <a class="pita-tab active" href="${pageContext.request.contextPath}/ManageNutrientsServlet">
                <i class="bi bi-table"></i> Recipe Nutrients
            </a>
            <a class="pita-tab" href="${pageContext.request.contextPath}/ManageIngredientNutrientsServlet">
                <i class="bi bi-list-columns-reverse"></i> Ingredient Nutrients
            </a>
        </div>

        <!-- Recipe Selector -->
        <div class="pita-card mb-24">
            <div class="pita-card-body">
                <form method="get" action="${pageContext.request.contextPath}/ManageNutrientsServlet">
                    <div style="display:flex;gap:12px;align-items:center;flex-wrap:wrap;">
                        <div style="flex:1;min-width:200px;">
                            <label class="fw-600 fs-13 mb-8 d-block">Select Recipe to Review</label>
                            <div class="input-icon-wrap">
                                <i class="bi bi-journal-richtext icon"></i>
                                <select id="recipeId" name="recipeID" onchange="this.form.submit()"
                                        style="padding-left:42px;">
                                    <option value="">— Select a recipe —</option>
                                    <%                  if (recipes != null) {
                                            for (Recipe recipe : recipes) {
                                    %>
                                    <option value="<%= recipe.getRecipeID()%>"
                                            <%= selectedRecipeID != null && selectedRecipeID == recipe.getRecipeID() ? "selected" : ""%>>
                                        <%= recipe.getRecipeName()%>
                                    </option>
                                    <% }
                  } %>
                                </select>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <!-- Nutrients Table -->
        <% if (nutrients != null && !nutrients.isEmpty()) {%>
        <div class="table-container">
            <div class="table-toolbar">
                <div>
                    <div class="fw-600" style="font-size:15px;">Nutrient Values</div>
                    <div class="text-muted fs-13">Automatically calculated from ingredient data</div>
                </div>
                <span class="badge badge-info"><%= nutrients.size()%> nutrients</span>
            </div>
            <div style="overflow-x:auto;">
                <table class="pita-table">
                    <thead>
                        <tr>
                            <th>Nutrient Category</th>
                            <th>Sub-Nutrient</th>
                            <th>Unit</th>
                            <th>Calculated Value</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            String currentCategory = "";
                            for (RecipeNutrient nutrient : nutrients) {
                                String category = nutrient.getNutrientName();
                        %>
                        <tr>
                            <td class="text-muted fs-13"><%= category != null ? category : "—"%></td>
                            <td class="fw-600"><%= nutrient.getSubNutrientName()%></td>
                            <td><span class="badge badge-secondary"><%= nutrient.getUnit()%></span></td>
                            <td>
                                <span class="fw-600 text-primary"><%= String.format("%.2f", nutrient.getNutrientValue())%></span>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <% if (selectedRecipeID != null) {%>
        <div class="d-flex gap-8 flex-wrap mt-16">
            <form method="post" action="${pageContext.request.contextPath}/VerifyRecipeServlet">
                <input type="hidden" name="recipeID" value="<%= selectedRecipeID%>">
                <button type="submit" name="action" value="verify" class="btn btn-primary">
                    <i class="bi bi-patch-check-fill"></i> Verify This Recipe
                </button>
            </form>
            <form method="post" action="${pageContext.request.contextPath}/VerifyRecipeServlet">
                <input type="hidden" name="recipeID" value="<%= selectedRecipeID%>">
                <button type="submit" name="action" value="reject" class="btn btn-outline-danger">
                    <i class="bi bi-x-circle"></i> Reject
                </button>
            </form>
        </div>
        <% } %>

        <% } else if (selectedRecipeID != null) { %>
        <div class="pita-card">
            <div class="pita-card-body">
                <div class="empty-state">
                    <div class="empty-state-icon"><i class="bi bi-clipboard2-x"></i></div>
                    <h3>No nutrients calculated yet</h3>
                    <p>This recipe's nutrients haven't been computed. Make sure all ingredients have nutrient data entered.</p>
                </div>
            </div>
        </div>
        <% } %>

        <!-- Success/error alerts -->
        <%
            String success = request.getParameter("success");
            if ("saved".equals(success)) {
        %>
        <div class="pita-alert pita-alert-success mt-16">
            <i class="bi bi-check-circle-fill"></i> Nutrient information saved successfully.
        </div>
        <%
        } else if ("verified".equals(success)) {
        %>
        <div class="pita-alert pita-alert-success mt-16">
            <i class="bi bi-patch-check-fill"></i> Recipe verified successfully.
        </div>
        <%
        } else if ("rejected".equals(success)) {
        %>
        <div class="pita-alert pita-alert-danger mt-16">
            <i class="bi bi-x-circle-fill"></i> Recipe has been rejected.
        </div>
        <% }%>

    </div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>