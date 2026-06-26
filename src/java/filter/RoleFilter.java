package filter;

import model.User;

import java.io.IOException;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebFilter("/*")
public class RoleFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req =
                (HttpServletRequest) request;

        HttpServletResponse res =
                (HttpServletResponse) response;

        String path = req.getRequestURI();

        // =========================
        // PUBLIC PAGES
        // =========================

        boolean isPublicPage =
                path.endsWith("login.jsp") ||
                path.endsWith("register.jsp") ||
                path.endsWith("accessDenied.jsp") ||
                path.contains("LoginServlet") ||
                path.contains("RegisterServlet") ||
                path.contains("/assets/");

        // Allow public pages
        if (isPublicPage) {
            chain.doFilter(request, response);
            return;
        }

        // =========================
        // SESSION CHECK
        // =========================

        HttpSession session = req.getSession(false);

        if (session == null ||
            session.getAttribute("user") == null) {

            res.sendRedirect(
                    req.getContextPath() + "/login.jsp"
            );
            return;
        }

        // =========================
        // GET USER ROLE
        // =========================

        User user = (User) session.getAttribute("user");

        String role = user.getRole();

        // =========================
        // ADMIN PAGES
        // =========================

        if (path.contains("/admin/")) {

            if (!role.equalsIgnoreCase("admin")) {

                res.sendRedirect(
                        req.getContextPath() + "/accessDenied.jsp"
                );
                return;
            }
        }

        // =========================
        // NUTRITION EXPERT PAGES
        // =========================

        if (path.contains("/nutrition/")) {

            if (!role.equalsIgnoreCase("nutrition_expert")) {

                res.sendRedirect(
                        req.getContextPath() + "/accessDenied.jsp"
                );
                return;
            }
        }

        // =========================
        // USER PAGES
        // =========================

        if (path.contains("/user/")) {

            if (!role.equalsIgnoreCase("user")) {

                res.sendRedirect(
                        req.getContextPath() + "/accessDenied.jsp"
                );
                return;
            }
        }

        // =========================
        // ALLOW REQUEST
        // =========================

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
