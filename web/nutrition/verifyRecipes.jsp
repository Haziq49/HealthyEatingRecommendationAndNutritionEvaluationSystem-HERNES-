<%-- Verify Recipes --%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="model.User"%>
<%@page import="model.Recipe"%>
<%@page import="java.util.List"%>

<%
    User user = (User) session.getAttribute("user");
    if (user == null || !user.getRole().equalsIgnoreCase("nutrition_expert")) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<Recipe> pendingRecipes = (List<Recipe>) request.getAttribute("pendingRecipes");
    request.setAttribute("activePage", "nutrition-verify");

    String successMsg = request.getParameter("success");
    String rejectMsg = request.getParameter("rejected");
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Verify Recipes | HERNES</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>

<%@ include file="includes/nutritionNavbar.jspf" %>

<div class="page-header">
  <div class="page-header-row">
    <div>
      <h1>Recipe Verification</h1>
      <p>Review and approve or reject pending recipe submissions from users.</p>
    </div>
    <% if (pendingRecipes != null && !pendingRecipes.isEmpty()) { %>
    <span class="badge badge-warning" style="font-size:14px;padding:8px 16px;">
      <i class="bi bi-hourglass-split"></i> <%= pendingRecipes.size() %> Pending
    </span>
    <% } %>
  </div>
</div>

<!-- Toast notifications -->
<% if ("verified".equals(successMsg)) { %>
<div class="pita-alert pita-alert-success mb-16">
  <i class="bi bi-check-circle-fill"></i> Recipe has been <strong>verified</strong> successfully.
</div>
<% } %>
<% if ("rejected".equals(rejectMsg)) { %>
<div class="pita-alert pita-alert-danger mb-16">
  <i class="bi bi-x-circle-fill"></i> Recipe has been <strong>rejected</strong>.
</div>
<% } %>

<!-- Confirmation Modal -->
<div class="modal fade" id="actionModal" tabindex="-1" aria-hidden="true">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title" id="actionModalTitle">Confirm Action</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <div class="modal-body">
        <p id="actionModalBody" style="font-size:14px;color:var(--text-muted);margin:0 0 12px;"></p>
        <div id="rejectionFeedbackArea" style="display:none;">
          <label for="modalFeedback" style="font-size:13px;font-weight:600;color:var(--text);margin-bottom:6px;display:block;">Provide Rejection Reason:</label>
          <textarea id="modalFeedback" class="form-control shadow-none" style="font-size:13px;font-family:'Poppins',sans-serif;min-height:90px;border-radius:var(--radius-md);border:1.5px solid var(--border);" placeholder="Explain why this recipe is being rejected (e.g. incorrect nutrient calculations, formatting issues)..."></textarea>
        </div>
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
        <button type="button" class="btn btn-primary" id="confirmActionBtn">Confirm</button>
      </div>
    </div>
  </div>
</div>
<form id="verifyActionForm" action="${pageContext.request.contextPath}/VerifyRecipeServlet" method="POST">
  <input type="hidden" name="recipeID" id="verifyRecipeID">
  <input type="hidden" name="action" id="verifyAction">
  <input type="hidden" name="feedback" id="verifyFeedback">
</form>

<div class="table-container">
  <div class="table-toolbar">
    <div>
      <div class="fw-600" style="font-size:15px;">Pending Recipes</div>
      <div class="text-muted fs-13">Review each recipe and take action below.</div>
    </div>
    <div class="table-search">
      <i class="bi bi-search search-icon"></i>
      <input type="text" id="verifySearch" placeholder="Search recipes...">
    </div>
  </div>

  <div style="overflow-x:auto;">
    <% if (pendingRecipes == null || pendingRecipes.isEmpty()) { %>
    <div class="empty-state" style="padding:60px;">
      <div class="empty-state-icon"><i class="bi bi-patch-check"></i></div>
      <h3>All caught up!</h3>
      <p>There are no pending recipes waiting for your verification at this time.</p>
    </div>
    <% } else { %>
    <table class="pita-table" id="verifyTable">
      <thead>
        <tr>
          <th>#</th>
          <th>Recipe Name</th>
          <th>Instructions</th>
          <th>Status</th>
          <th style="width:200px;">Actions</th>
        </tr>
      </thead>
      <tbody>
        <% for (Recipe recipe : pendingRecipes) { %>
        <tr>
          <td class="text-muted fs-13">#<%= recipe.getRecipeID() %></td>
          <td class="fw-600"><%= recipe.getRecipeName() %></td>
          <td class="text-muted fs-13" style="max-width:280px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">
            <%= recipe.getInstruction() != null ? recipe.getInstruction() : "No instructions provided." %>
          </td>
          <td>
            <span class="badge badge-warning">
              <i class="bi bi-hourglass-split"></i> <%= recipe.getVerificationStatus() %>
            </span>
          </td>
          <td>
            <div class="d-flex gap-8">
              <button type="button" class="btn btn-primary btn-sm"
                      onclick="triggerAction('<%= recipe.getRecipeID() %>', 'verify', '<%= recipe.getRecipeName() %>')">
                <i class="bi bi-check-lg"></i> Verify
              </button>
              <button type="button" class="btn btn-sm btn-outline-danger"
                      onclick="triggerAction('<%= recipe.getRecipeID() %>', 'reject', '<%= recipe.getRecipeName() %>')">
                <i class="bi bi-x-lg"></i> Reject
              </button>
            </div>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
    <% } %>
  </div>
</div>

</div><!-- /.pita-content -->
</div><!-- /.pita-main -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
function triggerAction(recipeId, action, recipeName) {
  document.getElementById('verifyRecipeID').value = recipeId;
  document.getElementById('verifyAction').value = action;
  document.getElementById('modalFeedback').value = '';

  const isVerify = action === 'verify';
  document.getElementById('actionModalTitle').innerHTML =
    isVerify ? '<i class="bi bi-check-circle text-success me-2"></i>Verify Recipe'
             : '<i class="bi bi-x-circle text-danger me-2"></i>Reject Recipe';
  document.getElementById('actionModalBody').innerHTML =
    `Are you sure you want to <strong>${action}</strong> the recipe: <em>"${recipeName}"</em>?`;
  
  const rejectionArea = document.getElementById('rejectionFeedbackArea');
  if (isVerify) {
    rejectionArea.style.display = 'none';
    document.getElementById('modalFeedback').removeAttribute('required');
  } else {
    rejectionArea.style.display = 'block';
    document.getElementById('modalFeedback').setAttribute('required', 'required');
  }

  const btn = document.getElementById('confirmActionBtn');
  btn.className = isVerify ? 'btn btn-primary' : 'btn btn-danger';
  btn.textContent = isVerify ? 'Verify' : 'Reject';

  new bootstrap.Modal(document.getElementById('actionModal')).show();
}

document.getElementById('confirmActionBtn').addEventListener('click', function() {
  const action = document.getElementById('verifyAction').value;
  if (action === 'reject') {
    const fbText = document.getElementById('modalFeedback').value.trim();
    if (fbText === '') {
      alert('Please enter a reason for rejection.');
      return;
    }
    document.getElementById('verifyFeedback').value = fbText;
  }
  document.getElementById('verifyActionForm').submit();
});

document.getElementById('verifySearch').addEventListener('input', function() {
  const q = this.value.toLowerCase();
  document.querySelectorAll('#verifyTable tbody tr').forEach(row => {
    row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
  });
});
</script>
</body>
</html>
