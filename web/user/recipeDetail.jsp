<%-- Recipe Detail --%>
  <%@ page contentType="text/html;charset=UTF-8" %>
    <%@ page import="java.util.List" %>
      <%@ page import="model.Recipe, model.User" %>
        <%@ page import="model.IngredientItem" %>
          <%@ page import="model.IngredientNutrient" %>
            <%@ page import="java.util.Map" %>

              <% Recipe recipe=(Recipe) request.getAttribute("recipe"); List<IngredientItem> ingredients = (List
                <IngredientItem>) request.getAttribute("ingredients");
                  Map<Integer, List<IngredientNutrient>> ingNutrientsMap = (Map<Integer, List<IngredientNutrient>>)
                      request.getAttribute("ingNutrientsMap");
                      request.setAttribute("activePage", "recipes");

                      User user = (User) session.getAttribute("user");
                      if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

                      String initials = "U";
                      if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
                      String[] parts = user.getUserName().trim().split("\\s+");
                      initials = parts[0].substring(0, 1).toUpperCase() + (parts.length > 1 ? parts[1].substring(0,
                      1).toUpperCase() : "");
                      }

                      String statusStr = "Pending";
                      String statusBadge = "badge-warning";
                      if (recipe != null && recipe.getVerificationStatus() != null &&
                      !recipe.getVerificationStatus().isEmpty()) {
                      statusStr = recipe.getVerificationStatus();
                      if ("Verified".equals(statusStr)) statusBadge = "badge-success";
                      else if ("Rejected".equals(statusStr)) statusBadge = "badge-danger";
                      }
                      %>

                      <!DOCTYPE html>
                      <html lang="en">

                      <head>
                        <meta charset="UTF-8">
                        <title>
                          <%= recipe !=null ? recipe.getRecipeName() : "Recipe Detail" %> | HERNES
                        </title>
                        <meta name="viewport" content="width=device-width, initial-scale=1.0">
                        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
                      </head>

                      <body>

                        <%@ include file="includes/userNavbar.jspf" %>

                          <!-- Breadcrumb / Header -->
                          <div class="page-header">
                            <div class="page-header-row">
                              <div>
                                <nav style="font-size:13px;color:var(--text-muted);margin-bottom:6px;">
                                  <a href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes"
                                    style="color:var(--primary);">My Recipes</a>
                                  <span style="margin:0 8px;">/</span>
                                  <span>
                                    <%= recipe !=null ? recipe.getRecipeName() : "Detail" %>
                                  </span>
                                </nav>
                                <h1>
                                  <%= recipe !=null ? recipe.getRecipeName() : "Recipe Detail" %>
                                </h1>
                                <div class="d-flex gap-8 align-items-center mt-8">
                                  <span class="badge <%= statusBadge %>">
                                    <%= statusStr %>
                                  </span>
                                  <% if (recipe !=null && recipe.getMealType() !=null &&
                                    !recipe.getMealType().isEmpty()) { %>
                                    <span class="badge badge-secondary"><i class="bi bi-clock"></i>
                                      <%= recipe.getMealType() %>
                                    </span>
                                    <% } %>
                                      <% if (recipe !=null && recipe.getPreferredCuisine() !=null &&
                                        !recipe.getPreferredCuisine().isEmpty()) { %>
                                        <span class="badge badge-info"><i class="bi bi-globe"></i>
                                          <%= recipe.getPreferredCuisine() %>
                                        </span>
                                        <% } %>
                                </div>
                              </div>
                              <div class="d-flex gap-8 flex-wrap">
                                <a class="btn btn-secondary"
                                  href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes">
                                  <i class="bi bi-arrow-left"></i> Back
                                </a>
                                <a class="btn btn-primary"
                                  href="${pageContext.request.contextPath}/NutritionServlet?action=evaluate&recipeID=<%= recipe != null ? recipe.getRecipeID() : "" %>">
                                  <i class="bi bi-bar-chart-line"></i> Evaluate Nutrition
                                </a>
                              </div>
                            </div>

                            <% if ("Rejected".equals(statusStr) && recipe !=null && recipe.getVerificationFeedback()
                              !=null && !recipe.getVerificationFeedback().trim().isEmpty()) { %>
                              <div class="pita-alert pita-alert-danger mb-24"
                                style="background:var(--danger-soft);color:var(--danger);border:1px solid rgba(239,68,68,0.2);padding:14px 20px;border-radius:var(--radius-md);display:flex;align-items:center;gap:12px;">
                                <i class="bi bi-exclamation-triangle-fill" style="font-size:18px;"></i>
                                <div>
                                  <strong>Recipe Rejected by Nutrition Expert:</strong>
                                  <%= recipe.getVerificationFeedback() %>
                                </div>
                              </div>
                              <% } %>

                                <!-- Two-column layout -->
                                <div style="display:grid;grid-template-columns:1fr 340px;gap:20px;align-items:start;">

                                  <!-- Left Column -->
                                  <div>

                                    <!-- Recipe Info Card -->
                                    <div class="pita-card mb-24">
                                      <div class="pita-card-header">
                                        <h3><i class="bi bi-info-circle text-primary me-2"></i>Recipe Information</h3>
                                      </div>
                                      <div class="pita-card-body">
                                        <div class="pita-form-grid">
                                          <div class="pita-form-group">
                                            <label>Dietary Goal</label>
                                            <input type="text" readonly
                                              value="<%= (recipe != null && recipe.getDietaryGoal() != null) ? recipe.getDietaryGoal() : "
                                              —" %>">
                                          </div>
                                          <div class="pita-form-group">
                                            <label>Food Preference</label>
                                            <input type="text" readonly
                                              value="<%= (recipe != null && recipe.getPreferenceType() != null) ? recipe.getPreferenceType() : "
                                              —" %>">
                                          </div>
                                          <div class="pita-form-group">
                                            <label>Preferred Cuisine</label>
                                            <input type="text" readonly
                                              value="<%= (recipe != null && recipe.getPreferredCuisine() != null) ? recipe.getPreferredCuisine() : "
                                              —" %>">
                                          </div>
                                          <div class="pita-form-group">
                                            <label>Meal Type</label>
                                            <input type="text" readonly
                                              value="<%= (recipe != null && recipe.getMealType() != null) ? recipe.getMealType() : "
                                              —" %>">
                                          </div>
                                          <div class="pita-form-group full">
                                            <label>Cooking Instructions</label>
                                            <textarea readonly
                                              style="min-height:140px;"><%= (recipe != null && recipe.getInstruction() != null) ? recipe.getInstruction() : "" %></textarea>
                                          </div>
                                        </div>
                                      </div>
                                    </div>

                                    <!-- Ingredients Table -->
                                    <div class="pita-card">
                                      <div class="pita-card-header">
                                        <h3><i class="bi bi-basket2-fill text-primary me-2"></i>Ingredients</h3>
                                        <span class="badge badge-secondary">
                                          <%= ingredients !=null ? ingredients.size() : 0 %> items
                                        </span>
                                      </div>
                                      <div style="overflow-x:auto;">
                                        <table class="pita-table">
                                          <thead>
                                            <tr>
                                              <th>Ingredient</th>
                                              <th>Quantity</th>
                                              <th>Unit</th>
                                              <th>Calories (per 100g)</th>
                                            </tr>
                                          </thead>
                                          <tbody>
                                            <% if (ingredients !=null && !ingredients.isEmpty()) { for (IngredientItem
                                              ing : ingredients) { String qty=(ing.getQuantity() !=null) ?
                                              ing.getQuantity().trim() : "" ; String unit=(ing.getUnit() !=null) ?
                                              ing.getUnit().trim() : "" ; %>
                                              <tr>
                                                <td class="fw-600">
                                                  <%= ing.getIngredientName() %>
                                                </td>
                                                <td>
                                                  <%= qty.isEmpty() ? "—" : qty %>
                                                </td>
                                                <td>
                                                  <%= unit.isEmpty() ? "—" : unit %>
                                                </td>
                                                <td>
                                                  <% if (ing.getCaloriesPer100g() !=null) { %>
                                                    <span class="badge badge-info"><i class="bi bi-fire"></i>
                                                      <%= String.format("%.0f", ing.getCaloriesPer100g()) %> kcal
                                                    </span>
                                                    <% } else { %>
                                                      <span class="text-muted">—</span>
                                                      <% } %>
                                                </td>
                                              </tr>
                                              <% } } else { %>
                                                <tr>
                                                  <td colspan="4">
                                                    <div class="empty-state" style="padding:30px;">
                                                      <div class="empty-state-icon"
                                                        style="width:56px;height:56px;font-size:24px;"><i
                                                          class="bi bi-basket"></i></div>
                                                      <h3 style="font-size:15px;">No ingredients recorded</h3>
                                                      <p>Edit this recipe to add ingredients.</p>
                                                    </div>
                                                  </td>
                                                </tr>
                                                <% } %>
                                          </tbody>
                                        </table>
                                      </div>
                                    </div>

                                  </div><!-- /left col -->

                                  <!-- Right Column — Nutrition Label -->
                                  <div>
                                    <div class="pita-card" style="position:sticky;top:80px;">
                                      <div class="pita-card-header">
                                        <h3><i class="bi bi-info-circle-fill text-primary me-2"></i>Ingredient Nutrients
                                        </h3>
                                        <p style="margin:0;">Values shown are per 100g.</p>
                                      </div>
                                      <div class="pita-card-body" style="padding:0;">
                                        <% if (ingredients !=null && !ingredients.isEmpty()) { %>
                                          <div class="accordion" id="ingredientNutrientsAccordion"
                                            style="border-radius:0;border:none;">
                                            <% int index=0; for (IngredientItem ing : ingredients) { index++;
                                              List<IngredientNutrient> nList = null;
                                              if (ingNutrientsMap != null) {
                                              nList = ingNutrientsMap.get(ing.getIngredientID());
                                              }
                                              %>
                                              <div class="accordion-item"
                                                style="border-left:none;border-right:none;border-radius:0;<%= index == 1 ? "
                                                border-top:none;" : "" %>">
                                                <h2 class="accordion-header">
                                                  <button class="accordion-button <%= index == 1 ? " : "collapsed" %>"
                                                    type="button" data-bs-toggle="collapse" data-bs-target="#collapse<%=
                                                      index %>"
                                                      style="background:#f8fafc;font-weight:600;font-size:14px;padding:12px
                                                      16px;">
                                                      <%= ing.getIngredientName() %>
                                                  </button>
                                                </h2>
                                                <div id="collapse<%= index %>"
                                                  class="accordion-collapse collapse <%= index == 1 ? " show" : "" %>"
                                                  data-bs-parent="#ingredientNutrientsAccordion">
                                                  <div class="accordion-body" style="padding:0;">
                                                    <% if (nList !=null && !nList.isEmpty()) { %>
                                                      <div class="nutrition-label"
                                                        style="border:none;max-width:none;border-radius:0;margin:0;">
                                                        <% for (IngredientNutrient n : nList) { %>
                                                          <div class="nutrient-row" style="padding:8px 16px;">
                                                            <span style="font-size:13px;">
                                                              <%= n.getSubNutrientName() %>
                                                            </span>
                                                            <span class="fw-600 fs-13">
                                                              <%= String.format("%.2f", n.getValuePer100g()) %>
                                                                <%= n.getUnit() %>
                                                            </span>
                                                          </div>
                                                          <% } %>
                                                      </div>
                                                      <% } else { %>
                                                        <div
                                                          style="padding:16px;text-align:center;color:var(--text-muted);font-size:13px;">
                                                          <i class="bi bi-info-circle mb-2" style="font-size:20px;"></i>
                                                          <div>No nutrition data available for this ingredient.</div>
                                                        </div>
                                                        <% } %>
                                                  </div>
                                                </div>
                                              </div>
                                              <% } %>
                                          </div>
                                          <% } else { %>
                                            <div class="empty-state" style="padding:30px;">
                                              <div class="empty-state-icon"
                                                style="width:56px;height:56px;font-size:24px;"><i
                                                  class="bi bi-basket"></i></div>
                                              <h3 style="font-size:15px;">No ingredients</h3>
                                              <p>Add ingredients to see their nutritional information.</p>
                                            </div>
                                            <% } %>
                                      </div>
                                    </div>
                                  </div><!-- /right col -->

                                </div><!-- /grid -->

                          </div><!-- /.pita-content -->
                          </div><!-- /.pita-main -->

                          <script
                            src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
                          <style>
                            @media (max-width:900px) {
                              div[style*="grid-template-columns:1fr 340px"] {
                                display: block !important;
                              }

                              div[style*="position:sticky"] {
                                position: static !important;
                                margin-top: 20px;
                              }
                            }
                          </style>
                      </body>

                      </html>