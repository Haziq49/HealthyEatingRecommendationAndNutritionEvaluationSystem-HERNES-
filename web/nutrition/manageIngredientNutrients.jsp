<%-- Manage Ingredient Nutrients --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="dao.IngredientNutrientDAO"%>
<%@page import="dao.RecipeIngredientDAO"%>
<%@page import="model.Recipe"%>
<%@page import="model.Ingredient"%>
<%@page import="model.User"%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"nutrition_expert".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    request.setAttribute("activePage", "nutrition-ingredient-nutrients");

    String displayName = user.getUserName() == null || user.getUserName().trim().isEmpty()
            ? "Nutrition Expert" : user.getUserName();

    List<Recipe> recipes = (List<Recipe>) request.getAttribute("recipes");
    List<Ingredient> ingredientList = (List<Ingredient>) request.getAttribute("ingredientList");
    Integer selectedRecipeID = (Integer) request.getAttribute("selectedRecipeID");
    IngredientNutrientDAO nutrientDAO = new IngredientNutrientDAO();
%>

<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Ingredient Nutrients | HERNES</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    </head>
    <body>

        <%@ include file="includes/nutritionNavbar.jspf" %>

        <div class="page-header">
            <div class="page-header-row">
                <div>
                    <h1>Ingredient Nutrient View</h1>
                    <p>View per-100g nutrient values for each ingredient in a recipe.</p>
                </div>
                <a class="btn btn-secondary" href="${pageContext.request.contextPath}/nutrition/dashboard.jsp">
                    <i class="bi bi-arrow-left"></i> Back to Dashboard
                </a>
            </div>
        </div>

        <!-- Tabs -->
        <div class="pita-tabs">
            <a class="pita-tab" href="${pageContext.request.contextPath}/ManageNutrientsServlet">
                <i class="bi bi-table"></i> Recipe Nutrients
            </a>
            <a class="pita-tab active" href="${pageContext.request.contextPath}/ManageIngredientNutrientsServlet">
                <i class="bi bi-list-columns-reverse"></i> Ingredient Nutrients
            </a>
        </div>

        <!-- Recipe Selector -->
        <div class="pita-card mb-24">
            <div class="pita-card-body">
                <form method="get" action="${pageContext.request.contextPath}/ManageIngredientNutrientsServlet">
                    <label class="fw-600 fs-13 mb-8 d-block">Select Recipe to View Ingredients</label>
                    <div style="display:flex;gap:12px;align-items:center;max-width:500px;">
                        <div class="input-icon-wrap" style="flex:1;">
                            <i class="bi bi-journal-richtext icon"></i>
                            <select id="recipeId" name="recipeID" onchange="this.form.submit()" style="padding-left:42px;">
                                <option value="">— Select a recipe —</option>
                                <% if (recipes != null) {
                    for (Recipe recipe : recipes) {%>
                                <option value="<%= recipe.getRecipeID()%>"
                                        <%= selectedRecipeID != null && selectedRecipeID == recipe.getRecipeID() ? "selected" : ""%>>
                                    <%= recipe.getRecipeName()%>
                                </option>
                                <% }
                } %>
                            </select>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <!-- Ingredients Table -->
        <% if (ingredientList != null && !ingredientList.isEmpty()) {%>
        <div class="table-container">
            <div class="table-toolbar">
                <div>
                    <div class="fw-600" style="font-size:15px;">Ingredient Nutrient Status</div>
                    <div class="text-muted fs-13"><%= ingredientList.size()%> ingredient(s) in this recipe</div>
                </div>
                <div class="table-search">
                    <i class="bi bi-search search-icon"></i>
                    <input type="text" id="ingSearch" placeholder="Search ingredients...">
                </div>
            </div>

            <div style="overflow-x:auto;">
                <table class="pita-table" id="ingTable">
                    <thead>
                        <tr>
                            <th>Ingredient</th>
                            <th>Status</th>
                            <th style="width:180px;">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            for (Ingredient ingredient : ingredientList) {
                                boolean exists = nutrientDAO.hasNutrientData(ingredient.getIngredientId());
                                Map<Integer, Double> nutrientValues = nutrientDAO.getNutrientValuesByIngredient(ingredient.getIngredientId());
                        %>
                        <tr>
                            <td class="fw-600"><%= ingredient.getIngredientName()%></td>
                            <td>
                                <% if (exists) { %>
                                <span class="badge badge-success"><i class="bi bi-check-circle-fill"></i> Data Available</span>
                                <% } else { %>
                                <span class="badge badge-warning"><i class="bi bi-exclamation-circle-fill"></i> Missing Data</span>
                                <% }%>
                            </td>
                            <td>
                                <button id="toggle_<%= ingredient.getIngredientId()%>"
                                        type="button"
                                        class="btn btn-secondary btn-sm"
                                        data-closed-label="View Nutrients"
                                        onclick="showForm('<%= ingredient.getIngredientId()%>')">
                                    <i class="bi bi-eye"></i> View Nutrients
                                </button>
                            </td>
                        </tr>

                        <!-- Expandable Nutrient Form Row -->
                        <tr id="form_<%= ingredient.getIngredientId()%>" style="display:none;background:var(--surface-2);">
                            <td colspan="3" style="padding:0;">
                                <div style="padding:24px;border-top:2px solid var(--primary-soft);">
                                    <div class="d-flex align-items-center gap-8 mb-16">
                                        <div class="stat-card-icon green" style="width:36px;height:36px;font-size:16px;flex-shrink:0;"><i class="bi bi-clipboard2-data"></i></div>
                                        <div>
                                            <div class="fw-600" style="font-size:15px;">Nutrient Data: <%= ingredient.getIngredientName()%></div>
                                            <div class="text-muted fs-13">
                                                Nutrient values per 100 grams of this ingredient.
                                                <a href="https://myfcd.moh.gov.my/" target="_blank" rel="noopener noreferrer" style="color:var(--primary);text-decoration:underline;margin-left:4px;font-weight:500;">
                                                    <i class="bi bi-box-arrow-up-right"></i> Look up on MyFCD
                                                </a>
                                            </div>
                                        </div>
                                    </div>

                                    <form method="post" action="${pageContext.request.contextPath}/SaveIngredientNutrientServlet">
                                        <input type="hidden" name="ingredientID" value="<%= ingredient.getIngredientId()%>">
                                        <input type="hidden" name="recipeID" value="<%= selectedRecipeID%>">

                                        <div style="overflow-x:auto;">
                                            <table class="pita-table" style="max-width:600px;">
                                                <thead>
                                                    <tr>
                                                        <th>Nutrient</th>
                                                        <th>Unit</th>
                                                        <th>Value per 100g</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <tr class="section-divider"><td colspan="3">Proximates</td></tr>
                                                    <tr><td>Water</td><td><span class="badge badge-secondary">g</span></td><td><input type="number" step="0.01" min="0" name="1" value="<%= nutrientValues.getOrDefault(1, 0.0)%>"></td></tr>
                                                    <tr><td>Energy</td><td><span class="badge badge-secondary">kcal</span></td><td><input type="number" step="0.01" min="0" name="2" value="<%= nutrientValues.getOrDefault(2, 0.0)%>"></td></tr>
                                                    <tr><td>Protein</td><td><span class="badge badge-secondary">g</span></td><td><input type="number" step="0.01" min="0" name="3" value="<%= nutrientValues.getOrDefault(3, 0.0)%>"></td></tr>
                                                    <tr><td>Fat</td><td><span class="badge badge-secondary">g</span></td><td><input type="number" step="0.01" min="0" name="4" value="<%= nutrientValues.getOrDefault(4, 0.0)%>"></td></tr>
                                                    <tr><td>Carbohydrate</td><td><span class="badge badge-secondary">g</span></td><td><input type="number" step="0.01" min="0" name="5" value="<%= nutrientValues.getOrDefault(5, 0.0)%>"></td></tr>
                                                    <tr><td>Fibre</td><td><span class="badge badge-secondary">g</span></td><td><input type="number" step="0.01" min="0" name="6" value="<%= nutrientValues.getOrDefault(6, 0.0)%>"></td></tr>
                                                    <tr><td>Ash</td><td><span class="badge badge-secondary">g</span></td><td><input type="number" step="0.01" min="0" name="7" value="<%= nutrientValues.getOrDefault(7, 0.0)%>"></td></tr>

                                                    <tr class="section-divider"><td colspan="3">Minerals</td></tr>
                                                    <tr><td>Calcium</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="8" value="<%= nutrientValues.getOrDefault(8, 0.0)%>" ></td></tr>
                                                    <tr><td>Iron</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="9" value="<%= nutrientValues.getOrDefault(9, 0.0)%>" ></td></tr>
                                                    <tr><td>Phosphorus</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="10" value="<%= nutrientValues.getOrDefault(10, 0.0)%>" ></td></tr>
                                                    <tr><td>Potassium</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="11" value="<%= nutrientValues.getOrDefault(11, 0.0)%>" ></td></tr>
                                                    <tr><td>Sodium</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="12" value="<%= nutrientValues.getOrDefault(12, 0.0)%>" ></td></tr>

                                                    <tr class="section-divider"><td colspan="3">Vitamins</td></tr>
                                                    <tr><td>Vitamin C</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="13" value="<%= nutrientValues.getOrDefault(13, 0.0)%>" ></td></tr>
                                                    <tr><td>Thiamin (B1)</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="14" value="<%= nutrientValues.getOrDefault(14, 0.0)%>" ></td></tr>
                                                    <tr><td>Riboflavin (B2)</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="15" value="<%= nutrientValues.getOrDefault(15, 0.0)%>" ></td></tr>
                                                    <tr><td>Niacin (B3)</td><td><span class="badge badge-secondary">mg</span></td><td><input type="number" step="0.01" min="0" name="16" value="<%= nutrientValues.getOrDefault(16, 0.0)%>" ></td></tr>
                                                    <tr><td>Retinol</td><td><span class="badge badge-secondary">µg</span></td><td><input type="number" step="0.01" min="0" name="17" value="<%= nutrientValues.getOrDefault(17, 0.0)%>" ></td></tr>
                                                    <tr><td>Carotenes</td><td><span class="badge badge-secondary">µg</span></td><td><input type="number" step="0.01" min="0" name="18" value="<%= nutrientValues.getOrDefault(18, 0.0)%>" ></td></tr>
                                                    <tr><td>Retinol Equivalents (RE)</td><td><span class="badge badge-secondary">µg</span></td><td><input type="number" step="0.01" min="0" name="19" value="<%= nutrientValues.getOrDefault(19, 0.0)%>"></td></tr>
                                                </tbody>
                                            </table>
                                        </div>

                                        <div class="d-flex gap-8 flex-wrap" style="margin-top:16px;">
                                            <button type="submit" class="btn btn-primary">
                                                <i class="bi bi-save"></i> Save Nutrients
                                            </button>
                                            <button type="button" class="btn btn-outline-secondary"
                                                    onclick="showForm('<%= ingredient.getIngredientId()%>')">
                                                Close
                                            </button>
                                        </div>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
        <% } else if (selectedRecipeID != null) { %>
        <div class="pita-card">
            <div class="pita-card-body">
                <div class="empty-state">
                    <div class="empty-state-icon"><i class="bi bi-basket-x"></i></div>
                    <h3>No ingredients found</h3>
                    <p>This recipe has no ingredients recorded yet. Add ingredients via the Recipes section.</p>
                </div>
            </div>
        </div>
        <% } else { %>
        <div class="pita-card">
            <div class="pita-card-body">
                <div class="empty-state">
                    <div class="empty-state-icon"><i class="bi bi-journal-richtext"></i></div>
                    <h3>Select a recipe above</h3>
                    <p>Choose a recipe from the dropdown to manage its ingredient nutrient data.</p>
                </div>
            </div>
        </div>
        <% } %>

        <!-- Success alert -->
        <%
            String saved = request.getParameter("success");
            if ("saved".equals(saved)) {
        %>
        <div class="pita-alert pita-alert-success mt-16">
            <i class="bi bi-check-circle-fill"></i> Nutrient information saved successfully.
        </div>
        <% }%>

    </div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
                                                        function showForm(id) {
                                                            const row = document.getElementById("form_" + id);
                                                            const button = document.getElementById("toggle_" + id);
                                                            const isOpen = row.style.display !== "none";
                                                            row.style.display = isOpen ? "none" : "table-row";
                                                            button.innerHTML = isOpen
                                                                    ? `<i class="bi bi-eye"></i> ${button.getAttribute('data-closed-label')}`
                                                                    : `<i class="bi bi-x-lg"></i> Close`;
                                                        }

                                                        const ingSearch = document.getElementById('ingSearch');
                                                        if (ingSearch) {
                                                            ingSearch.addEventListener('input', function () {
                                                                const q = this.value.toLowerCase();
                                                                document.querySelectorAll('#ingTable tbody tr:not([id^="form_"])').forEach(row => {
                                                                    row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
                                                                });
                                                            });
                                                        }
</script>
</body>
</html>
