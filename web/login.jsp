<%-- Login Page --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Login | HERNES</title>
  <meta name="description" content="Login to HERNES — Healthy Eating Recommendation & Nutrition Evaluation System">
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
    <p>Healthy Eating Recommendation &amp; Nutrition Evaluation System</p>

    <ul class="auth-features">
      <li>
        <i class="bi bi-stars"></i>
        Personalized recipe recommendations
      </li>
      <li>
        <i class="bi bi-bar-chart-line-fill"></i>
        Full nutrition evaluation tools
      </li>
      <li>
        <i class="bi bi-patch-check-fill"></i>
        Expert-verified recipe database
      </li>
      <li>
        <i class="bi bi-shield-check"></i>
        Secure, role-based access
      </li>
    </ul>
  </div>

  <!-- Right Form Panel -->
  <div class="auth-form-panel">
    <div class="auth-form-inner">

      <div style="margin-bottom:32px;">
        <h2>Welcome Back 👋</h2>
        <p>Sign in to your HERNES account to continue.</p>
      </div>

      <form action="${pageContext.request.contextPath}/LoginServlet" method="post">
        <input type="hidden" name="action" value="login">

        <% if (request.getAttribute("error") != null) { %>
        <div class="pita-alert pita-alert-danger mb-16">
          <i class="bi bi-exclamation-circle-fill"></i> <%= request.getAttribute("error") %>
        </div>
        <% } %>

        <% if ("1".equals(request.getParameter("registered"))) { %>
        <div class="pita-alert pita-alert-success mb-16">
          <i class="bi bi-check-circle-fill"></i> Registration successful! Please sign in.
        </div>
        <% } %>

        <div class="pita-form-group">
          <label for="email">Email Address</label>
          <div class="input-icon-wrap">
            <i class="bi bi-envelope icon"></i>
            <input id="email" type="email" name="email" placeholder="you@example.com" required>
          </div>
        </div>

        <div class="pita-form-group">
          <label for="password">Password</label>
          <div class="input-icon-wrap">
            <i class="bi bi-lock icon"></i>
            <input id="password" type="password" name="password" placeholder="Enter your password" required>
          </div>
        </div>

        <button type="submit" class="btn btn-primary w-100" style="border-radius:var(--radius-md);padding:12px;font-size:15px;margin-top:8px;">
          <i class="bi bi-box-arrow-in-right"></i> Sign In
        </button>

        <div style="text-align:center;margin-top:20px;font-size:13.5px;color:var(--text-muted);">
          Don't have an account?
          <a href="${pageContext.request.contextPath}/register.jsp" style="color:var(--primary);font-weight:600;">Create one here</a>
        </div>
      </form>

    </div>
  </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
