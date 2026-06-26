package controller;

import dao.UserDAO;
import model.User;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class LoginServlet extends HttpServlet {

    private static final Logger LOGGER = Logger.getLogger(LoginServlet.class.getName());
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if (action == null) {
            request.setAttribute("error", "Invalid request: action not provided.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        switch (action) {
            case "login":
                handleLogin(request, response);
                break;

            case "logout":
                handleLogout(request, response);
                break;

            default:
                request.setAttribute("error", "Invalid action: " + action);
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                break;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if (action == null) {
            request.getRequestDispatcher("/welcome.jsp").forward(request, response);
            return;
        }

        switch (action) {
            case "logout":
                handleLogout(request, response);
                break;

            case "loginPage":
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                break;

            case "welcomePage":
                request.getRequestDispatcher("/welcome.jsp").forward(request, response);
                break;

            default:
                request.setAttribute("error", "Unknown action: " + action);
                request.getRequestDispatcher("/welcome.jsp").forward(request, response);
                break;
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {

            request.setAttribute("error", "Please enter email and password.");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        User authenticatedUser = userDAO.authenticateUser(email, password);

        if (authenticatedUser != null) {

            // Create session
            HttpSession session = request.getSession(true);

            session.setAttribute("user", authenticatedUser);
            session.setAttribute("role", authenticatedUser.getRole());

            LOGGER.log(Level.INFO,
                    "Login successful: {0} ({1})",
                    new Object[]{email, authenticatedUser.getRole()});

            // =========================
            // ROLE-BASED REDIRECTION
            // =========================

            String role = authenticatedUser.getRole();

            if (role.equalsIgnoreCase("admin")) {

                response.sendRedirect(
                        request.getContextPath() + "/admin/dashboard.jsp"
                );

            } else if (role.equalsIgnoreCase("nutrition_expert")) {

                response.sendRedirect(
                        request.getContextPath() + "/nutrition/dashboard.jsp"
                );

            } else if (role.equalsIgnoreCase("user")) {

                response.sendRedirect(
                        request.getContextPath() + "/user/dashboard.jsp"
                );

            } else {

                // Unknown role
                session.invalidate();

                request.setAttribute("error", "Unauthorized role.");
                request.getRequestDispatcher("/login.jsp")
                        .forward(request, response);
            }

        } else {

            request.setAttribute("error", "Invalid email or password.");
            request.getRequestDispatcher("/login.jsp")
                    .forward(request, response);

            LOGGER.log(Level.WARNING,
                    "Login failed for: {0}", email);
        }
    }

    private void handleLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
            LOGGER.log(Level.INFO, "User logged out successfully.");
        }

        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}
