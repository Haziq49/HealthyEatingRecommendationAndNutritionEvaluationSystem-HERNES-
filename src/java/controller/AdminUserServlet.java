package controller;

import dao.UserDAO;
import model.User;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminUserServlet")
public class AdminUserServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User loggedInUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (loggedInUser == null || !"admin".equalsIgnoreCase(loggedInUser.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");
        String targetUserID = request.getParameter("targetUserID");

        if (action == null) {
            response.sendRedirect(request.getContextPath() + "/admin/manageUsers.jsp");
            return;
        }

        if ("Add".equals(action)) {
            String userName = trim(request.getParameter("userName"));
            String email = trim(request.getParameter("email"));
            String password = trim(request.getParameter("password"));
            String role = trim(request.getParameter("role"));

            if (userName.isEmpty() || email.isEmpty() || password.isEmpty() || role.isEmpty()) {
                session.setAttribute("errorMessage", "All fields are required to add a user.");
            } else if (userDAO.emailExists(email)) {
                session.setAttribute("errorMessage", "The email '" + email + "' is already registered.");
            } else {
                User newUser = new User();
                newUser.setUserID(generateUserId());
                newUser.setUserName(userName);
                newUser.setEmail(email);
                newUser.setPassword(password);
                newUser.setRole(role);

                boolean ok = userDAO.registerUser(newUser);
                if (ok) {
                    session.setAttribute("successMessage", "User '" + userName + "' added successfully.");
                } else {
                    session.setAttribute("errorMessage", "Failed to add user to the database.");
                }
            }
        } else if ("Edit".equals(action)) {
            if (targetUserID == null || targetUserID.trim().isEmpty()) {
                session.setAttribute("errorMessage", "User ID is missing for the edit operation.");
            } else {
                String userName = trim(request.getParameter("userName"));
                String email = trim(request.getParameter("email"));
                String password = trim(request.getParameter("password"));
                String role = trim(request.getParameter("role"));

                if (userName.isEmpty() || email.isEmpty() || role.isEmpty()) {
                    session.setAttribute("errorMessage", "Name, Email, and Role are required.");
                } else if (userDAO.emailExistsExceptSelf(email, targetUserID)) {
                    session.setAttribute("errorMessage", "The email '" + email + "' is already used by another account.");
                } else {
                    User existingUser = userDAO.getUserById(targetUserID);
                    if (existingUser == null) {
                        session.setAttribute("errorMessage", "User not found.");
                    } else {
                        // Prevent role modification for self
                        if (targetUserID.equals(loggedInUser.getUserID())) {
                            role = loggedInUser.getRole(); // Force original role
                        }
                        
                        existingUser.setUserName(userName);
                        existingUser.setEmail(email);
                        existingUser.setRole(role);
                        
                        boolean updatePassword = !password.isEmpty();
                        if (updatePassword) {
                            existingUser.setPassword(password);
                        }
                        
                        boolean ok = userDAO.updateUser(existingUser, updatePassword);
                        if (ok) {
                            // Update session user if editing self
                            if (targetUserID.equals(loggedInUser.getUserID())) {
                                session.setAttribute("user", existingUser);
                            }
                            session.setAttribute("successMessage", "User account updated successfully.");
                        } else {
                            session.setAttribute("errorMessage", "Failed to update user in the database.");
                        }
                    }
                }
            }
        } else if ("Delete".equals(action)) {
            if (targetUserID == null || targetUserID.trim().isEmpty()) {
                session.setAttribute("errorMessage", "User ID is missing for the delete operation.");
            } else if (targetUserID.equals(loggedInUser.getUserID())) {
                session.setAttribute("errorMessage", "You cannot delete your own account.");
            } else {
                boolean ok = userDAO.deleteUser(targetUserID);
                if (ok) {
                    session.setAttribute("successMessage", "User account deleted successfully.");
                } else {
                    session.setAttribute("errorMessage", "Failed to delete user. The user might have associated records.");
                }
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/manageUsers.jsp");
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private String generateUserId() {
        long suffix = System.currentTimeMillis() % 100000000L;
        return "U" + suffix;
    }
}
