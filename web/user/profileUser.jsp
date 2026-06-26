<%-- User Profile --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User, dao.RecommendationPreferenceDAO, model.RecommendationPreference"%>

<%!
    private String escapeAttr(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("\"", "&quot;").replace("<", "&lt;").replace(">", "&gt;");
    }
    private String sel(String opt, String current) {
        return opt.equals(current) ? "selected" : "";
    }
%>

<%
    request.setAttribute("activePage", "profile");
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }

    String email = user.getEmail();
    String password = user.getPassword();

    RecommendationPreferenceDAO prefDAO = new RecommendationPreferenceDAO();
    RecommendationPreference pref = prefDAO.getPreferencesByUserID(user.getUserID());

    String initials = "U";
    if (user.getUserName() != null && !user.getUserName().trim().isEmpty()) {
        String[] parts = user.getUserName().trim().split("\\s+");
        initials = parts[0].substring(0, 1).toUpperCase() + (parts.length > 1 ? parts[1].substring(0, 1).toUpperCase() : "");
    }

    String dg = (pref != null && pref.getDietaryGoal() != null) ? pref.getDietaryGoal() : "";
    String pc = (pref != null && pref.getPreferredCuisine() != null) ? pref.getPreferredCuisine() : "";
    String mt = (pref != null && pref.getMealType() != null) ? pref.getMealType() : "";
    String pt = (pref != null && pref.getPreferenceType() != null) ? pref.getPreferenceType() : "";
    String al = (pref != null && pref.getActivityLevel() != null) ? pref.getActivityLevel() : "";
    String allergies = (pref != null && pref.getAllergies() != null) ? pref.getAllergies() : "";

    int age = (pref != null) ? pref.getAge() : 0;
    double height = (pref != null) ? pref.getHeight() : 0.0;
    double weight = (pref != null) ? pref.getWeight() : 0.0;
    String gender = (pref != null && pref.getGender() != null) ? pref.getGender() : "";

    double bmr = 0.0;
    double tdee = 0.0;
    double targetKcal = 0.0;
    double proteinTarget = 0.0;
    double carbTarget = 0.0;
    double fatTarget = 0.0;

    boolean hasDemographics = age > 0 && height > 0 && weight > 0 && !gender.isEmpty();
    if (hasDemographics) {
        if ("Male".equalsIgnoreCase(gender)) {
            bmr = 10 * weight + 6.25 * height - 5 * age + 5;
        } else {
            bmr = 10 * weight + 6.25 * height - 5 * age - 161;
        }

        double multiplier = 1.2;
        if ("Moderate".equalsIgnoreCase(al)) {
            multiplier = 1.4;
        } else if ("High".equalsIgnoreCase(al)) {
            multiplier = 1.725;
        }
        tdee = bmr * multiplier;

        if ("Weight Loss".equalsIgnoreCase(dg)) {
            targetKcal = tdee - 500;
            carbTarget = (targetKcal * 0.40) / 4;
            proteinTarget = (targetKcal * 0.30) / 4;
            fatTarget = (targetKcal * 0.30) / 9;
        } else if ("Muscle Gain".equalsIgnoreCase(dg)) {
            targetKcal = tdee + 300;
            carbTarget = (targetKcal * 0.45) / 4;
            proteinTarget = (targetKcal * 0.30) / 4;
            fatTarget = (targetKcal * 0.25) / 9;
        } else {
            targetKcal = tdee;
            carbTarget = (targetKcal * 0.50) / 4;
            proteinTarget = (targetKcal * 0.20) / 4;
            fatTarget = (targetKcal * 0.30) / 9;
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My Profile | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/userNavbar.jspf" %>

<div class="page-header">
  <h1>My Profile</h1>
  <p>Manage your account information and dietary preference settings.</p>
</div>

<% if ("1".equals(request.getParameter("success"))) { %>
<div class="pita-alert pita-alert-success mb-16" id="successAlert">
  <i class="bi bi-check-circle-fill"></i> Preferences saved successfully!
</div>
<% } %>

<div style="display:grid;grid-template-columns:280px 1fr;gap:20px;align-items:start;">

  <!-- Profile Card -->
  <div class="pita-card" style="position:sticky;top:80px;">
    <div class="pita-card-body" style="text-align:center;padding:28px;">
      <div style="width:80px;height:80px;border-radius:50%;background:linear-gradient(135deg,#a855f7,#ec4899);color:#fff;font-size:28px;font-weight:700;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;">
        <%= initials %>
      </div>
      <div class="fw-600" style="font-size:18px;"><%= escapeAttr(user.getUserName()) %></div>
      <div class="text-muted fs-13" style="margin-top:4px;"><%= escapeAttr(email) %></div>
      <div style="margin-top:12px;">
        <span class="badge badge-user"><%= escapeAttr(user.getRole() != null ? user.getRole() : "user") %></span>
      </div>

      <% if (pref != null) { %>
      <div style="margin-top:20px;border-top:1px solid var(--border);padding-top:16px;text-align:left;">
        <div class="text-muted fs-13 fw-600 mb-8">Current Preferences</div>
        <div class="d-flex gap-8 flex-wrap">
          <% if (!dg.isEmpty()) { %><span class="badge badge-success"><%= dg %></span><% } %>
          <% if (!pt.isEmpty()) { %><span class="badge badge-info"><%= pt %></span><% } %>
          <% if (!pc.isEmpty()) { %><span class="badge badge-secondary"><i class="bi bi-globe"></i> <%= pc %></span><% } %>
          <% if (!mt.isEmpty()) { %><span class="badge badge-secondary"><i class="bi bi-clock"></i> <%= mt %></span><% } %>
        </div>
      </div>
      <% } %>

      <% if (hasDemographics) { %>
      <div style="margin-top:20px;border-top:1px solid var(--border);padding-top:16px;text-align:left;">
        <div class="text-muted fs-13 fw-600 mb-8">Daily Nutrition Targets</div>
        <div style="display:flex;flex-direction:column;gap:8px;">
          <div style="display:flex;justify-content:space-between;font-size:13px;">
            <span class="text-muted">Target Calories:</span>
            <span class="fw-700" style="color:var(--primary);"><%= String.format("%.0f", targetKcal) %> kcal</span>
          </div>
          <div style="display:flex;justify-content:space-between;font-size:13px;">
            <span class="text-muted">BMR / TDEE:</span>
            <span class="fw-600"><%= String.format("%.0f", bmr) %> / <%= String.format("%.0f", tdee) %></span>
          </div>
          <div style="display:flex;justify-content:space-between;font-size:13px;border-top:1px dashed var(--border);padding-top:6px;margin-top:2px;">
            <span class="text-muted">Protein:</span>
            <span class="fw-600"><%= String.format("%.1f", proteinTarget) %>g</span>
          </div>
          <div style="display:flex;justify-content:space-between;font-size:13px;">
            <span class="text-muted">Carbs:</span>
            <span class="fw-600"><%= String.format("%.1f", carbTarget) %>g</span>
          </div>
          <div style="display:flex;justify-content:space-between;font-size:13px;">
            <span class="text-muted">Fats:</span>
            <span class="fw-600"><%= String.format("%.1f", fatTarget) %>g</span>
          </div>
        </div>
      </div>
      <% } %>
    </div>
  </div>

  <!-- Preferences Form -->
  <div class="pita-card">
    <div class="pita-card-header">
      <div>
        <h3><i class="bi bi-sliders text-primary me-2"></i>Dietary Preferences</h3>
        <p>These settings control your personalized recipe recommendations.</p>
      </div>
    </div>
    <div class="pita-card-body">
      <form action="${pageContext.request.contextPath}/RecommendationPreferenceServlet" method="post">
        <input type="hidden" name="action" value="savePreferences">

        <!-- Account Info (readonly) -->
        <div style="border:1px solid var(--border);border-radius:var(--radius-md);padding:16px;background:var(--surface-2);margin-bottom:20px;">
          <div class="fw-600 fs-13 mb-8 text-muted">Account Information</div>
          <div class="pita-form-grid">
            <div class="pita-form-group" style="margin-bottom:0;">
              <label>Email Address</label>
              <div class="input-icon-wrap">
                <i class="bi bi-envelope icon"></i>
                <input type="text" value="<%= escapeAttr(email) %>" readonly>
              </div>
            </div>
            <div class="pita-form-group" style="margin-bottom:0;">
              <label>Password</label>
              <div class="input-icon-wrap">
                <i class="bi bi-lock icon"></i>
                <input type="password" id="passwordField" value="<%= escapeAttr(password) %>" readonly>
              </div>
              <button type="button" class="btn btn-sm btn-outline-secondary" style="margin-top:6px;"
                      onclick="togglePasswordVisibility()">
                <i class="bi bi-eye" id="pwEyeIcon"></i> Show Password
              </button>
            </div>
          </div>
        </div>

        <!-- Preferences Grid -->
        <div class="pita-form-grid">
          <div class="pita-form-group">
            <label for="dietaryGoal">Dietary Goal</label>
            <div class="input-icon-wrap">
              <i class="bi bi-bullseye icon"></i>
              <select id="dietaryGoal" name="dietaryGoal">
                <option value="Weight Loss" <%= sel("Weight Loss", dg) %>>Weight Loss</option>
                <option value="Muscle Gain" <%= sel("Muscle Gain", dg) %>>Muscle Gain</option>
                <option value="Healthy Eating" <%= sel("Healthy Eating", dg) %>>Healthy Eating</option>
                <option value="Maintain Weight" <%= sel("Maintain Weight", dg) %>>Maintain Weight</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="preferenceType">Food Preference</label>
            <div class="input-icon-wrap">
              <i class="bi bi-heart icon"></i>
              <select id="preferenceType" name="preferenceType">
                <option value="Vegetarian" <%= sel("Vegetarian", pt) %>>Vegetarian</option>
                <option value="Vegan" <%= sel("Vegan", pt) %>>Vegan</option>
                <option value="High Protein" <%= sel("High Protein", pt) %>>High Protein</option>
                <option value="Low Sugar" <%= sel("Low Sugar", pt) %>>Low Sugar</option>
                <option value="Low Fat" <%= sel("Low Fat", pt) %>>Low Fat</option>
                <option value="Halal" <%= sel("Halal", pt) %>>Halal</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="preferredCuisine">Preferred Cuisine</label>
            <div class="input-icon-wrap">
              <i class="bi bi-globe icon"></i>
              <select id="preferredCuisine" name="preferredCuisine">
                <option value="Malaysian" <%= sel("Malaysian", pc) %>>Malaysian</option>
                <option value="Western" <%= sel("Western", pc) %>>Western</option>
                <option value="Chinese" <%= sel("Chinese", pc) %>>Chinese</option>
                <option value="Korean" <%= sel("Korean", pc) %>>Korean</option>
                <option value="Japanese" <%= sel("Japanese", pc) %>>Japanese</option>
                <option value="Indian" <%= sel("Indian", pc) %>>Indian</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="mealType">Preferred Meal Type</label>
            <div class="input-icon-wrap">
              <i class="bi bi-clock icon"></i>
              <select id="mealType" name="mealType">
                <option value="Breakfast" <%= sel("Breakfast", mt) %>>Breakfast</option>
                <option value="Lunch" <%= sel("Lunch", mt) %>>Lunch</option>
                <option value="Dinner" <%= sel("Dinner", mt) %>>Dinner</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="activityLevel">Activity Level</label>
            <div class="input-icon-wrap">
              <i class="bi bi-activity icon"></i>
              <select id="activityLevel" name="activityLevel">
                <option value="Low" <%= sel("Low", al) %>>Low</option>
                <option value="Moderate" <%= sel("Moderate", al) %>>Moderate</option>
                <option value="High" <%= sel("High", al) %>>High</option>
              </select>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="allergies">Allergies / Restrictions</label>
            <div class="input-icon-wrap">
              <i class="bi bi-exclamation-triangle icon"></i>
              <input id="allergies" type="text" name="allergies"
                     value="<%= escapeAttr(allergies) %>"
                     placeholder="e.g. Peanut, Milk, Gluten">
            </div>
          </div>

          <div class="pita-form-group">
            <label for="age">Age (years)</label>
            <div class="input-icon-wrap">
              <i class="bi bi-calendar-event icon"></i>
              <input id="age" type="number" name="age" min="1" max="120"
                     value="<%= age > 0 ? age : "" %>"
                     placeholder="e.g. 25" required>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="height">Height (cm)</label>
            <div class="input-icon-wrap">
              <i class="bi bi-rulers icon"></i>
              <input id="height" type="number" name="height" step="0.1" min="30" max="250"
                     value="<%= height > 0.0 ? height : "" %>"
                     placeholder="e.g. 175.5" required>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="weight">Weight (kg)</label>
            <div class="input-icon-wrap">
              <i class="bi bi-speedometer icon"></i>
              <input id="weight" type="number" name="weight" step="0.1" min="10" max="300"
                     value="<%= weight > 0.0 ? weight : "" %>"
                     placeholder="e.g. 70.2" required>
            </div>
          </div>

          <div class="pita-form-group">
            <label for="gender">Gender</label>
            <div class="input-icon-wrap">
              <i class="bi bi-gender-ambiguous icon"></i>
              <select id="gender" name="gender" required>
                <option value="" disabled <%= gender.isEmpty() ? "selected" : "" %>>Select Gender</option>
                <option value="Male" <%= sel("Male", gender) %>>Male</option>
                <option value="Female" <%= sel("Female", gender) %>>Female</option>
              </select>
            </div>
          </div>
        </div>

        <div class="d-flex gap-8 flex-wrap" style="border-top:1px solid var(--border);padding-top:20px;margin-top:8px;">
          <button class="btn btn-primary" type="submit">
            <i class="bi bi-check-lg"></i> Save Preferences
          </button>
          <a class="btn btn-secondary" href="${pageContext.request.contextPath}/RecommendationServlet">
            <i class="bi bi-stars"></i> View Recommendations
          </a>
        </div>
      </form>
    </div>
  </div>

</div><!-- /grid -->

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
function togglePasswordVisibility() {
  const field = document.getElementById('passwordField');
  const icon = document.getElementById('pwEyeIcon');
  const isPassword = field.type === 'password';
  field.type = isPassword ? 'text' : 'password';
  icon.className = isPassword ? 'bi bi-eye-slash' : 'bi bi-eye';
}

<% if ("1".equals(request.getParameter("success"))) { %>
// Auto-dismiss success alert
setTimeout(() => {
  const alert = document.getElementById('successAlert');
  if (alert) alert.style.opacity = '0';
  setTimeout(() => { if (alert) alert.remove(); }, 400);
}, 3500);
window.history.replaceState({}, document.title, '${pageContext.request.contextPath}/user/profileUser.jsp');
<% } %>
</script>
<style>
#successAlert { transition: opacity 0.4s; }
@media (max-width:768px) {
  div[style*="grid-template-columns:280px 1fr"] { display:block!important; }
  div[style*="position:sticky"] { position:static!important;margin-bottom:20px; }
}
</style>
</body>
</html>
