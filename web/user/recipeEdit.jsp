<%-- Edit Recipe --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.IngredientItem,model.Recipe,model.User" %>

<%! private String selected(String actual, String expected) {
        return expected != null && expected.equals(actual) ? "selected" : "";
    }
%>

<%
    request.setAttribute("activePage", "recipes");
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        initials = parts[0].substring(0, 1).toUpperCase() + (parts.length > 1 ? parts[1].substring(0, 1).toUpperCase() : "");
    }

    Recipe r = (Recipe) request.getAttribute("recipe");
    if (r == null) { response.sendRedirect(request.getContextPath() + "/RecipeServlet?action=listRecipes"); return; }

    List<IngredientItem> ingredients = (List<IngredientItem>) request.getAttribute("ingredients");
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Edit Recipe | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <nav style="font-size:13px;color:var(--text-muted);margin-bottom:6px;">
        <a href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes" style="color:var(--primary);">My Recipes</a>
        <span style="margin:0 8px;">/</span>
        <span>Edit: <%= r.getRecipeName() %></span>
      </nav>
      <h1>Edit Recipe</h1>
      <p>Modify the recipe details and ingredients, then save your changes.</p>
    </div>
    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes">
      <i class="bi bi-arrow-left"></i> Back to Recipes
    </a>
  </div>
</div>

<div class="pita-card">
  <div class="pita-card-header">
    <h3><i class="bi bi-pencil-square text-primary me-2"></i>Recipe Details</h3>
    <p>Recipe ID: <strong>#<%= r.getRecipeID() %></strong></p>
  </div>
  <div class="pita-card-body">

    <form action="${pageContext.request.contextPath}/RecipeServlet" method="post">
      <input type="hidden" name="action" value="updateRecipe">
      <input type="hidden" name="recipeID" value="<%= r.getRecipeID() %>">

      <!-- Basic Info -->
      <div class="pita-form-group">
        <label for="recipeName">Recipe Name *</label>
        <div class="input-icon-wrap">
          <i class="bi bi-journal-richtext icon"></i>
          <input id="recipeName" type="text" name="recipeName"
                 value="<%= r.getRecipeName() %>" required>
        </div>
      </div>

      <div class="pita-form-group">
        <label for="instruction">Cooking Instructions *</label>
        <textarea id="instruction" name="instruction" required style="min-height:160px;"><%= r.getInstruction() %></textarea>
      </div>

      <!-- Tags -->
      <div style="border-top:1px solid var(--border);padding-top:20px;margin-bottom:20px;">
        <div class="mb-16">
          <div class="fw-600" style="font-size:15px;">Recommendation Tags</div>
          <div class="text-muted fs-13">These help match this recipe to the right users.</div>
        </div>
        <div class="pita-form-grid">
          <div class="pita-form-group">
            <label for="dietaryGoal">Dietary Goal</label>
            <div class="input-icon-wrap">
              <i class="bi bi-bullseye icon"></i>
              <select id="dietaryGoal" name="dietaryGoal">
                <option value="">Select goal</option>
                <option value="Weight Loss"    <%= selected(r.getDietaryGoal(), "Weight Loss") %>>Weight Loss</option>
                <option value="Muscle Gain"    <%= selected(r.getDietaryGoal(), "Muscle Gain") %>>Muscle Gain</option>
                <option value="Healthy Eating" <%= selected(r.getDietaryGoal(), "Healthy Eating") %>>Healthy Eating</option>
                <option value="Maintain Weight"<%= selected(r.getDietaryGoal(), "Maintain Weight") %>>Maintain Weight</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="preferenceType">Food Preference</label>
            <div class="input-icon-wrap">
              <i class="bi bi-heart icon"></i>
              <select id="preferenceType" name="preferenceType">
                <option value="">Select preference</option>
                <option value="Vegetarian"  <%= selected(r.getPreferenceType(), "Vegetarian") %>>Vegetarian</option>
                <option value="Vegan"       <%= selected(r.getPreferenceType(), "Vegan") %>>Vegan</option>
                <option value="High Protein"<%= selected(r.getPreferenceType(), "High Protein") %>>High Protein</option>
                <option value="Low Sugar"   <%= selected(r.getPreferenceType(), "Low Sugar") %>>Low Sugar</option>
                <option value="Low Fat"     <%= selected(r.getPreferenceType(), "Low Fat") %>>Low Fat</option>
                <option value="Halal"       <%= selected(r.getPreferenceType(), "Halal") %>>Halal</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="preferredCuisine">Preferred Cuisine</label>
            <div class="input-icon-wrap">
              <i class="bi bi-globe icon"></i>
              <select id="preferredCuisine" name="preferredCuisine">
                <option value="">Select cuisine</option>
                <option value="Malaysian"<%= selected(r.getPreferredCuisine(), "Malaysian") %>>Malaysian</option>
                <option value="Western"  <%= selected(r.getPreferredCuisine(), "Western") %>>Western</option>
                <option value="Chinese"  <%= selected(r.getPreferredCuisine(), "Chinese") %>>Chinese</option>
                <option value="Korean"   <%= selected(r.getPreferredCuisine(), "Korean") %>>Korean</option>
                <option value="Japanese" <%= selected(r.getPreferredCuisine(), "Japanese") %>>Japanese</option>
                <option value="Indian"   <%= selected(r.getPreferredCuisine(), "Indian") %>>Indian</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="mealType">Meal Type</label>
            <div class="input-icon-wrap">
              <i class="bi bi-clock icon"></i>
              <select id="mealType" name="mealType">
                <option value="">Select meal type</option>
                <option value="Breakfast"<%= selected(r.getMealType(), "Breakfast") %>>Breakfast</option>
                <option value="Lunch"    <%= selected(r.getMealType(), "Lunch") %>>Lunch</option>
                <option value="Dinner"   <%= selected(r.getMealType(), "Dinner") %>>Dinner</option>
              </select>
            </div>
          </div>
        </div>
      </div>

      <!-- Ingredients -->
      <div style="border-top:1px solid var(--border);padding-top:20px;margin-bottom:20px;">
        <div class="d-flex justify-content-between align-items-center mb-16">
          <div>
            <div class="fw-600" style="font-size:15px;">Ingredients</div>
            <div class="text-muted fs-13">Edit existing or add new ingredients.</div>
          </div>
          <button type="button" class="btn btn-secondary btn-sm" onclick="addIngredientRow()">
            <i class="bi bi-plus-lg"></i> Add Ingredient
          </button>
        </div>

        <!-- Column headers -->
        <div style="display:grid;grid-template-columns:1fr 120px 100px 44px;gap:10px;margin-bottom:8px;padding:0 4px;">
          <span class="text-muted fs-13 fw-600">Ingredient Name</span>
          <span class="text-muted fs-13 fw-600">Quantity</span>
          <span class="text-muted fs-13 fw-600">Unit</span>
          <span></span>
        </div>

        <div id="ingredientsWrap">
          <% if (ingredients != null && !ingredients.isEmpty()) {
              for (IngredientItem ing : ingredients) {
                  String unitValue = (ing.getUnit() == null) ? "" : ing.getUnit().trim().toLowerCase();
                  String qtyValue = (ing.getQuantity() == null) ? "" : ing.getQuantity();
          %>
          <div class="ingredient-row">
            <input type="text" name="ingredientName"
                   placeholder="Ingredient name" required
                   value="<%= ing.getIngredientName() %>">
            <input type="number" name="quantity"
                   placeholder="Qty" step="0.01" min="0" required
                   value="<%= qtyValue %>">
            <select name="unit" required>
              <option value="">Unit</option>
              <option value="g"  <%= ("g".equals(unitValue) || "g".equals(unitValue) || "grams".equals(unitValue)) ? "selected" : "" %>>g</option>
              <option value="kg" <%= ("kg".equals(unitValue) || "kg".equals(unitValue) || "kilograms".equals(unitValue)) ? "selected" : "" %>>kg</option>
            </select>
            <button type="button" class="remove-btn" onclick="removeRow(this)" title="Remove">
              <i class="bi bi-dash"></i>
            </button>
          </div>
          <%  }
              } else { %>
          <div class="ingredient-row">
            <input type="text" name="ingredientName" placeholder="Ingredient name" required>
            <input type="number" name="quantity" placeholder="Qty" step="0.01" min="0" required>
            <select name="unit" required>
              <option value="">Unit</option>
              <option value="g">g</option>
              <option value="kg">kg</option>
            </select>
            <button type="button" class="remove-btn" onclick="removeRow(this)" title="Remove">
              <i class="bi bi-dash"></i>
            </button>
          </div>
          <% } %>
        </div>
      </div>

      <!-- Actions -->
      <div class="d-flex gap-8 flex-wrap" style="border-top:1px solid var(--border);padding-top:20px;">
        <button class="btn btn-primary" type="submit">
          <i class="bi bi-check-lg"></i> Update Recipe
        </button>
        <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes">
          Cancel
        </a>
      </div>

    </form>
  </div>
</div>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
function addIngredientRow(name = '', quantity = '', unit = '') {
  const wrap = document.getElementById("ingredientsWrap");
  const div = document.createElement("div");
  const nu = (unit || '').toString().trim().toLowerCase();
  div.className = "ingredient-row";
  div.innerHTML = `
    <input type="text" name="ingredientName" placeholder="Ingredient name" required value="\${name}">
    <input type="number" name="quantity" placeholder="Qty" step="0.01" min="0" required value="\${quantity}">
    <select name="unit" required>
      <option value="">Unit</option>
      <option value="g"  \${nu === 'g' || nu === 'gram' || nu === 'grams' ? 'selected' : ''}>g</option>
      <option value="kg" \${nu === 'kg' || nu === 'kilogram' || nu === 'kilograms' ? 'selected' : ''}>kg</option>
    </select>
    <button type="button" class="remove-btn" onclick="removeRow(this)" title="Remove">
      <i class="bi bi-dash"></i>
    </button>
  `;
  wrap.appendChild(div);
  div.querySelector('input[name="ingredientName"]').focus();
}

function removeRow(btn) {
  const wrap = document.getElementById("ingredientsWrap");
  if (wrap.children.length > 1) btn.closest(".ingredient-row").remove();
}
</script>
</body>
</html>