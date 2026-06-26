<%-- Add Recipe --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User"%>

<%
    request.setAttribute("activePage", "add-recipe");
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        initials = parts[0].substring(0, 1).toUpperCase() + (parts.length > 1 ? parts[1].substring(0, 1).toUpperCase() : "");
    }
    String errorMsg = (String) request.getAttribute("errorMessage");
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Add Recipe | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Add New Recipe</h1>
      <p>Fill in the details below to add a recipe to your collection.</p>
    </div>
    <a class="btn btn-secondary" href="${pageContext.request.contextPath}/RecipeServlet?action=listRecipes">
      <i class="bi bi-arrow-left"></i> Back to Recipes
    </a>
  </div>
</div>

<% if (errorMsg != null && !errorMsg.isEmpty()) { %>
<div class="pita-alert pita-alert-danger mb-16">
  <i class="bi bi-exclamation-circle-fill"></i> <%= errorMsg %>
</div>
<% } %>

<div class="pita-card">
  <div class="pita-card-header">
    <h3><i class="bi bi-journal-plus text-primary me-2"></i>Recipe Details</h3>
    <p>All fields marked * are required</p>
  </div>
  <div class="pita-card-body">

    <form action="${pageContext.request.contextPath}/RecipeServlet" method="post" id="addRecipeForm">
      <input type="hidden" name="action" value="addRecipe">

      <!-- Basic Info -->
      <div class="mb-24">
        <div class="pita-form-group">
          <label for="recipeName">Recipe Name *</label>
          <div class="input-icon-wrap">
            <i class="bi bi-journal-richtext icon"></i>
            <input id="recipeName" type="text" name="recipeName" placeholder="e.g. Nasi Lemak, Grilled Chicken" required value="${param.recipeName}">
          </div>
        </div>

        <div class="pita-form-group">
          <label for="instruction">Cooking Instructions *</label>
          <textarea id="instruction" name="instruction" placeholder="Describe step-by-step how to prepare this recipe..." required style="min-height:160px;">${param.instruction}</textarea>
        </div>
      </div>

      <!-- Tags -->
      <div style="border-top:1px solid var(--border);padding-top:20px;margin-bottom:20px;">
        <div class="mb-16">
          <div class="fw-600" style="font-size:15px;">Recommendation Tags</div>
          <div class="text-muted fs-13">Help our system recommend this recipe to the right users.</div>
        </div>
        <div class="pita-form-grid">
          <div class="pita-form-group">
            <label for="dietaryGoal">Dietary Goal</label>
            <div class="input-icon-wrap">
              <i class="bi bi-bullseye icon"></i>
              <select id="dietaryGoal" name="dietaryGoal">
                <option value="">Select goal</option>
                <option value="Weight Loss">Weight Loss</option>
                <option value="Muscle Gain">Muscle Gain</option>
                <option value="Healthy Eating">Healthy Eating</option>
                <option value="Maintain Weight">Maintain Weight</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="preferenceType">Food Preference</label>
            <div class="input-icon-wrap">
              <i class="bi bi-heart icon"></i>
              <select id="preferenceType" name="preferenceType">
                <option value="">Select preference</option>
                <option value="Vegetarian">Vegetarian</option>
                <option value="Vegan">Vegan</option>
                <option value="High Protein">High Protein</option>
                <option value="Low Sugar">Low Sugar</option>
                <option value="Low Fat">Low Fat</option>
                <option value="Halal">Halal</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="preferredCuisine">Preferred Cuisine</label>
            <div class="input-icon-wrap">
              <i class="bi bi-globe icon"></i>
              <select id="preferredCuisine" name="preferredCuisine">
                <option value="">Select cuisine</option>
                <option value="Malaysian">Malaysian</option>
                <option value="Western">Western</option>
                <option value="Chinese">Chinese</option>
                <option value="Korean">Korean</option>
                <option value="Japanese">Japanese</option>
                <option value="Indian">Indian</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="mealType">Meal Type</label>
            <div class="input-icon-wrap">
              <i class="bi bi-clock icon"></i>
              <select id="mealType" name="mealType">
                <option value="">Select meal type</option>
                <option value="Breakfast">Breakfast</option>
                <option value="Lunch">Lunch</option>
                <option value="Dinner">Dinner</option>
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
            <div class="text-muted fs-13">Add all the ingredients used in this recipe.</div>
          </div>
          <button type="button" class="btn btn-secondary btn-sm" onclick="addIngredientRow()">
            <i class="bi bi-plus-lg"></i> Add Ingredient
          </button>
        </div>

        <!-- Header row -->
        <div style="display:grid;grid-template-columns:1fr 120px 100px 44px;gap:10px;margin-bottom:8px;padding:0 4px;">
          <span class="text-muted fs-13 fw-600">Ingredient Name</span>
          <span class="text-muted fs-13 fw-600">Quantity</span>
          <span class="text-muted fs-13 fw-600">Unit</span>
          <span></span>
        </div>

        <div id="ingredientsWrap">
          <div class="ingredient-row">
            <input type="text" name="ingredientName" placeholder="e.g. Rice, Chicken" required>
            <input type="number" name="quantity" placeholder="0.0" step="0.01" min="0" required>
            <select name="unit" required>
              <option value="">Unit</option>
              <option value="g">g</option>
              <option value="kg">kg</option>
            </select>
            <button type="button" class="remove-btn" onclick="removeRow(this)" title="Remove">
              <i class="bi bi-dash"></i>
            </button>
          </div>
        </div>
      </div>

      <!-- Actions -->
      <div class="d-flex gap-8 flex-wrap" style="border-top:1px solid var(--border);padding-top:20px;">
        <button class="btn btn-primary" type="submit">
          <i class="bi bi-check-lg"></i> Save Recipe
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
function addIngredientRow() {
  const wrap = document.getElementById("ingredientsWrap");
  const div = document.createElement("div");
  div.className = "ingredient-row";
  div.innerHTML = `
    <input type="text" name="ingredientName" placeholder="e.g. Rice, Chicken" required>
    <input type="number" name="quantity" placeholder="0.0" step="0.01" min="0" required>
    <select name="unit" required>
      <option value="">Unit</option>
      <option value="g">g</option>
      <option value="kg">kg</option>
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
  if (wrap.children.length > 1) {
    btn.closest(".ingredient-row").remove();
  }
}
</script>
</body>
</html>
