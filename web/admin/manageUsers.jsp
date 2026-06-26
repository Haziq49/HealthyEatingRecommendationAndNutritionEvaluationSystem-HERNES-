<%@page contentType="text/html" pageEncoding="UTF-8" %>
  <%@page import="model.User, dao.UserDAO, java.util.List" %>

    <% User sessionUser=(User) session.getAttribute("user"); if (sessionUser==null ||
      !sessionUser.getRole().equalsIgnoreCase("admin")) { response.sendRedirect(request.getContextPath() + "/login.jsp"
      ); return; } request.setAttribute("activePage", "admin-users" ); String
      displayName=sessionUser.getUserName()==null || sessionUser.getUserName().trim().isEmpty() ? "Admin" :
      sessionUser.getUserName(); UserDAO userDAO=new UserDAO(); List<User> users = userDAO.getAllUsers();

      String successMsg = (String) session.getAttribute("successMessage");
      String errorMsg = (String) session.getAttribute("errorMessage");
      session.removeAttribute("successMessage");
      session.removeAttribute("errorMessage");
      %>

      <!DOCTYPE html>
      <html lang="en">

      <head>
        <meta charset="UTF-8">
        <title>Manage Users | HERNES</title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
      </head>

      <body>

        <%@ include file="includes/adminNavbar.jspf" %>

          <div class="page-header">
            <div class="page-header-row">
              <div>
                <h1>User Management</h1>
                <p>Review, monitor and manage all registered accounts on the platform.</p>
              </div>
              <div class="d-flex gap-8 flex-wrap">
                <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addUserModal">
                  <i class="bi bi-person-plus-fill"></i> Add User
                </button>
                <a class="btn btn-secondary" href="${pageContext.request.contextPath}/admin/dashboard.jsp">
                  <i class="bi bi-arrow-left"></i> Back to Dashboard
                </a>
              </div>
            </div>
          </div>

          <% if (successMsg !=null) { %>
            <div class="alert alert-success alert-dismissible fade show" role="alert"
              style="margin-bottom:20px;border-radius:var(--radius-md);">
              <i class="bi bi-check-circle-fill me-2"></i>
              <%= successMsg %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
            <% } %>
              <% if (errorMsg !=null) { %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert"
                  style="margin-bottom:20px;border-radius:var(--radius-md);">
                  <i class="bi bi-exclamation-triangle-fill me-2"></i>
                  <%= errorMsg %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
                <% } %>

                  <!-- Stats mini row -->
                  <div class="stat-cards"
                    style="grid-template-columns:repeat(auto-fit,minmax(160px,1fr));margin-bottom:20px;">
                    <div class="stat-card" style="padding:16px;">
                      <div class="stat-card-icon blue"
                        style="width:40px;height:40px;font-size:18px;margin-bottom:10px;"><i
                          class="bi bi-people-fill"></i></div>
                      <h3 style="font-size:24px;">
                        <%= users !=null ? users.size() : 0 %>
                      </h3>
                      <p class="label">Total Users</p>
                    </div>
                    <div class="stat-card" style="padding:16px;">
                      <div class="stat-card-icon purple"
                        style="width:40px;height:40px;font-size:18px;margin-bottom:10px;"><i
                          class="bi bi-shield-fill"></i></div>
                      <h3 style="font-size:24px;">
                        <% int adminCount=0; if (users !=null) for (User u : users) if
                          ("admin".equalsIgnoreCase(u.getRole())) adminCount++; out.print(adminCount); %>
                      </h3>
                      <p class="label">Administrators</p>
                    </div>
                    <div class="stat-card" style="padding:16px;">
                      <div class="stat-card-icon teal"
                        style="width:40px;height:40px;font-size:18px;margin-bottom:10px;"><i
                          class="bi bi-person-badge-fill"></i></div>
                      <h3 style="font-size:24px;">
                        <% int expertCount=0; if (users !=null) for (User u : users) if
                          ("nutrition_expert".equalsIgnoreCase(u.getRole())) expertCount++; out.print(expertCount); %>
                      </h3>
                      <p class="label">Nutrition Experts</p>
                    </div>
                    <div class="stat-card" style="padding:16px;">
                      <div class="stat-card-icon green"
                        style="width:40px;height:40px;font-size:18px;margin-bottom:10px;"><i
                          class="bi bi-person-fill"></i></div>
                      <h3 style="font-size:24px;">
                        <% int userCount=0; if (users !=null) for (User u : users) if
                          ("user".equalsIgnoreCase(u.getRole())) userCount++; out.print(userCount); %>
                      </h3>
                      <p class="label">Regular Users</p>
                    </div>
                  </div>

                  <!-- Add User Modal -->
                  <div class="modal fade" id="addUserModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered">
                      <div class="modal-content">
                        <form action="${pageContext.request.contextPath}/AdminUserServlet" method="post">
                          <input type="hidden" name="action" value="Add">
                          <div class="modal-header">
                            <h5 class="modal-title"><i class="bi bi-person-plus-fill text-primary me-2"></i>Add New User
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                          </div>
                          <div class="modal-body">
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Full Name</label>
                              <input type="text" name="userName" class="form-control" required
                                placeholder="Enter full name"
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Email Address</label>
                              <input type="email" name="email" class="form-control" required
                                placeholder="Enter email address"
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Password</label>
                              <input type="password" name="password" class="form-control" required
                                placeholder="Enter secure password"
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Role</label>
                              <select name="role" class="form-select" required
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;background-color:var(--surface);">
                                <option value="user">User</option>
                                <option value="nutrition_expert">Nutrition Expert</option>
                                <option value="admin">Administrator</option>
                              </select>
                            </div>
                          </div>
                          <div class="modal-footer">
                            <button type="button" class="btn btn-outline-secondary"
                              data-bs-dismiss="modal">Cancel</button>
                            <button type="submit" class="btn btn-primary">
                              <i class="bi bi-check-circle-fill"></i> Save User
                            </button>
                          </div>
                        </form>
                      </div>
                    </div>
                  </div>

                  <!-- Edit User Modal -->
                  <div class="modal fade" id="editModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered">
                      <div class="modal-content">
                        <form action="${pageContext.request.contextPath}/AdminUserServlet" method="post">
                          <input type="hidden" name="action" value="Edit">
                          <input type="hidden" name="targetUserID" id="editTargetID" value="">
                          <div class="modal-header">
                            <h5 class="modal-title"><i class="bi bi-pencil-fill text-primary me-2"></i>Edit User Account
                            </h5>
                            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                          </div>
                          <div class="modal-body">
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">User ID</label>
                              <input type="text" id="editDisplayID" class="form-control" readonly
                                style="background-color:var(--surface-2);border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Full Name</label>
                              <input type="text" name="userName" id="editUserName" class="form-control" required
                                placeholder="Enter full name"
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Email Address</label>
                              <input type="email" name="email" id="editEmail" class="form-control" required
                                placeholder="Enter email address"
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group mb-16" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Password <span class="text-muted"
                                  style="font-size:11px;font-weight:400;">(leave blank to keep current)</span></label>
                              <input type="password" name="password" class="form-control"
                                placeholder="Enter new password (optional)"
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;">
                            </div>
                            <div class="pita-form-group" style="display:flex;flex-direction:column;gap:6px;">
                              <label class="form-label fw-600">Role</label>
                              <select name="role" id="editRole" class="form-select" required
                                style="border:1px solid var(--border);border-radius:var(--radius-md);padding:10px 14px;background-color:var(--surface);">
                                <option value="user">User</option>
                                <option value="nutrition_expert">Nutrition Expert</option>
                                <option value="admin">Administrator</option>
                              </select>
                              <div id="selfRoleWarning" class="form-text text-warning mt-4 d-none"
                                style="font-size:12px;">
                                <i class="bi bi-exclamation-triangle"></i> You cannot change your own Administrator
                                role.
                              </div>
                            </div>
                          </div>
                          <div class="modal-footer">
                            <button type="button" class="btn btn-outline-secondary"
                              data-bs-dismiss="modal">Cancel</button>
                            <button type="submit" class="btn btn-primary">
                              <i class="bi bi-check-circle-fill"></i> Save Changes
                            </button>
                          </div>
                        </form>
                      </div>
                    </div>
                  </div>

                  <!-- Delete Confirm Modal -->
                  <div class="modal fade" id="deleteModal" tabindex="-1" aria-hidden="true">
                    <div class="modal-dialog modal-dialog-centered">
                      <div class="modal-content">
                        <div class="modal-header">
                          <h5 class="modal-title"><i
                              class="bi bi-exclamation-triangle-fill text-danger me-2"></i>Confirm Delete</h5>
                          <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                        </div>
                        <div class="modal-body">
                          <p style="font-size:14px;color:var(--text-muted);margin:0;">
                            Are you sure you want to permanently delete this user account? This action <strong>cannot be
                              undone</strong>.
                          </p>
                        </div>
                        <div class="modal-footer">
                          <button type="button" class="btn btn-outline-secondary"
                            data-bs-dismiss="modal">Cancel</button>
                          <button type="button" class="btn btn-danger" id="confirmDeleteBtn">
                            <i class="bi bi-trash"></i> Delete User
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                  <form id="deleteUserForm" action="${pageContext.request.contextPath}/AdminUserServlet" method="post">
                    <input type="hidden" name="action" value="Delete">
                    <input type="hidden" name="targetUserID" id="deleteTargetID" value="">
                  </form>

                  <!-- Users Table -->
                  <div class="table-container">
                    <div class="table-toolbar">
                      <div class="table-search">
                        <i class="bi bi-search search-icon"></i>
                        <input type="text" id="userSearch" placeholder="Search users by name, email or role...">
                      </div>
                      <div class="table-filters" id="roleFilters">
                        <button class="filter-btn active" data-filter="all">All</button>
                        <button class="filter-btn" data-filter="admin">Admin</button>
                        <button class="filter-btn" data-filter="nutrition_expert">Expert</button>
                        <button class="filter-btn" data-filter="user">User</button>
                      </div>
                    </div>

                    <div style="overflow-x:auto;">
                      <table class="pita-table" id="usersTable">
                        <thead>
                          <tr>
                            <th>User ID</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th style="width:120px;">Action</th>
                          </tr>
                        </thead>
                        <tbody>
                          <% if (users !=null && !users.isEmpty()) { for (User u : users) { String
                            role=u.getRole()==null ? "user" : u.getRole(); String roleBadge="admin"
                            .equalsIgnoreCase(role) ? "badge-admin" : "nutrition_expert" .equalsIgnoreCase(role)
                            ? "badge-nutrition_expert" : "badge-user" ; String roleLabel="admin" .equalsIgnoreCase(role)
                            ? "Admin" : "nutrition_expert" .equalsIgnoreCase(role) ? "Nutrition Expert" : "User" ; %>
                            <tr data-role="<%= role.toLowerCase() %>">
                              <td class="text-muted fs-13">#<%= u.getUserID() %>
                              </td>
                              <td>
                                <div class="d-flex align-items-center gap-8">
                                  <div
                                    style="width:32px;height:32px;border-radius:50%;background:linear-gradient(135deg,#a855f7,#ec4899);color:#fff;font-size:12px;font-weight:600;display:flex;align-items:center;justify-content:center;flex-shrink:0;">
                                    <% String uName=u.getUserName() !=null ? u.getUserName().trim() : "?" ;
                                      out.print(uName.length()> 0 ? String.valueOf(uName.charAt(0)).toUpperCase() :
                                      "?");
                                      %>
                                  </div>
                                  <span class="fw-600">
                                    <%= u.getUserName() %>
                                  </span>
                                </div>
                              </td>
                              <td class="text-muted fs-13">
                                <%= u.getEmail() %>
                              </td>
                              <td><span class="badge <%= roleBadge %>">
                                  <%= roleLabel %>
                                </span></td>
                              <td>
                                <div class="d-flex gap-8 align-items-center">
                                  <button class="btn btn-sm btn-outline-primary"
                                    onclick="openEditModal('<%= u.getUserID() %>', '<%= u.getUserName().replace("'", "\\'") %>', '<%= u.getEmail().replace("'", "\\'") %>', '<%= role %>', <%= u.getUserID().equals(sessionUser.getUserID()) %>)"
                                    title="Edit user">
                                    <i class="bi bi-pencil"></i>
                                  </button>
                                  <% if (!u.getUserID().equals(sessionUser.getUserID())) { %>
                                    <button class="btn btn-sm btn-outline-danger"
                                      onclick="confirmDelete('<%= u.getUserID() %>')" title="Delete user">
                                      <i class="bi bi-trash"></i>
                                    </button>
                                    <% } else { %>
                                      <span class="badge badge-secondary">You</span>
                                      <% } %>
                                </div>
                              </td>
                            </tr>
                            <% } } else { %>
                              <tr>
                                <td colspan="5">
                                  <div class="empty-state">
                                    <div class="empty-state-icon"><i class="bi bi-people"></i></div>
                                    <h3>No users found</h3>
                                    <p>Registered users will appear here once people sign up.</p>
                                  </div>
                                </td>
                              </tr>
                              <% } %>
                        </tbody>
                      </table>
                    </div>
                  </div>

                  </div><!-- /.pita-content -->
                  </div><!-- /.pita-main -->

                  <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
                  <script>
                    // Client-side search
                    document.getElementById('userSearch').addEventListener('input', function () {
                      filterTable();
                    });

                    // Role filter buttons
                    document.querySelectorAll('.filter-btn').forEach(btn => {
                      btn.addEventListener('click', function () {
                        document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                        this.classList.add('active');
                        filterTable();
                      });
                    });

                    function filterTable() {
                      const query = document.getElementById('userSearch').value.toLowerCase();
                      const activeFilter = document.querySelector('.filter-btn.active').dataset.filter;
                      document.querySelectorAll('#usersTable tbody tr').forEach(row => {
                        const text = row.textContent.toLowerCase();
                        const role = row.dataset.role || '';
                        const matchesSearch = text.includes(query);
                        const matchesFilter = activeFilter === 'all' || role === activeFilter;
                        row.style.display = matchesSearch && matchesFilter ? '' : 'none';
                      });
                    }

                    // Edit user modal open
                    function openEditModal(userId, userName, email, role, isSelf) {
                      document.getElementById('editTargetID').value = userId;
                      document.getElementById('editDisplayID').value = userId;
                      document.getElementById('editUserName').value = userName;
                      document.getElementById('editEmail').value = email;

                      const roleSelect = document.getElementById('editRole');
                      roleSelect.value = role;

                      const selfWarning = document.getElementById('selfRoleWarning');
                      if (isSelf) {
                        roleSelect.disabled = true;
                        selfWarning.classList.remove('d-none');
                      } else {
                        roleSelect.disabled = false;
                        selfWarning.classList.add('d-none');
                      }

                      new bootstrap.Modal(document.getElementById('editModal')).show();
                    }

                    // Enable disabled role select option before form submission so it is sent to servlet
                    document.querySelector('#editModal form').addEventListener('submit', function () {
                      document.getElementById('editRole').disabled = false;
                    });

                    // Delete confirmation
                    function confirmDelete(userId) {
                      document.getElementById('deleteTargetID').value = userId;
                      new bootstrap.Modal(document.getElementById('deleteModal')).show();
                    }

                    document.getElementById('confirmDeleteBtn').addEventListener('click', function () {
                      document.getElementById('deleteUserForm').submit();
                    });
                  </script>
      </body>

      </html>