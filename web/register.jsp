<%-- Register Page --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Create Account | HERNES</title>
  <meta name="description" content="Create your HERNES account — Healthy Eating Recommendation & Nutrition Evaluation System">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>

<body style="margin:0;background:var(--bg);">

<div class="auth-wrapper">

  <!-- Left Hero Panel -->
  <div class="auth-hero-panel">
    <div class="brand-logo">
      <img src="${pageContext.request.contextPath}/assets/images/hernes-logo.png" alt="HERNES Logo" style="width:80px;height:80px;object-fit:contain;background:#fff;border-radius:16px;padding:8px;">
    </div>
    <h1>HERNES</h1>
    <p>Join thousands of users who track their nutrition and discover healthy recipes every day.</p>

    <ul class="auth-features" style="margin-top:24px;">
      <li>
        <i class="bi bi-journal-richtext"></i>
        Create and manage your own recipes
      </li>
      <li>
        <i class="bi bi-stars"></i>
        Get AI-powered meal recommendations
      </li>
      <li>
        <i class="bi bi-bar-chart-line-fill"></i>
        Evaluate nutritional content instantly
      </li>
      <li>
        <i class="bi bi-heart-pulse-fill"></i>
        Tailored to your health goals
      </li>
    </ul>
  </div>

  <!-- Right Form Panel -->
  <div class="auth-form-panel">
    <div class="auth-form-inner">

      <div style="margin-bottom:32px;">
        <h2>Create Your Account</h2>
        <p>Start your healthy eating journey with HERNES today.</p>
      </div>

      <form action="${pageContext.request.contextPath}/RegisterServlet" method="post">

        <% if (request.getAttribute("error") != null) { %>
        <div class="pita-alert pita-alert-danger mb-16">
          <i class="bi bi-exclamation-circle-fill"></i> <%= request.getAttribute("error") %>
        </div>
        <% } %>

        <div class="pita-form-group">
          <label for="userName">Full Name</label>
          <div class="input-icon-wrap">
            <i class="bi bi-person icon"></i>
            <input id="userName" type="text" name="userName" placeholder="John Doe" required
                   value="<%= request.getAttribute("userName") != null ? request.getAttribute("userName") : "" %>">
          </div>
        </div>

        <div class="pita-form-group">
          <label for="email">Email Address</label>
          <div class="input-icon-wrap">
            <i class="bi bi-envelope icon"></i>
            <input id="email" type="email" name="email" placeholder="you@example.com" required
                   value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>">
          </div>
        </div>

        <div class="pita-form-group">
          <label for="password">Password</label>
          <div class="input-icon-wrap">
            <i class="bi bi-lock icon"></i>
            <input id="password" type="password" name="password" placeholder="Create a strong password" required>
          </div>
        </div>

        <div class="pita-form-group">
          <label for="confirmPassword">Confirm Password</label>
          <div class="input-icon-wrap">
            <i class="bi bi-lock-fill icon"></i>
            <input id="confirmPassword" type="password" name="confirmPassword" placeholder="Repeat your password" required>
          </div>
        </div>

        <button type="submit" class="btn btn-primary w-100" style="border-radius:var(--radius-md);padding:12px;font-size:15px;margin-top:8px;">
          <i class="bi bi-person-plus-fill"></i> Create Account
        </button>

        <div style="text-align:center;margin-top:20px;font-size:13.5px;color:var(--text-muted);">
          Already have an account?
          <a href="${pageContext.request.contextPath}/login.jsp" style="color:var(--primary);font-weight:600;">Sign in here</a>
        </div>
      </form>

    </div>
  </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
