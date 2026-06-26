package controller;

import dao.RecommendationDAO;
import dao.RecommendationPreferenceDAO;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Recipe;
import model.RecommendationPreference;
import model.User;

public class RecommendationServlet extends HttpServlet {

    private RecommendationDAO recommendationDAO;
    private RecommendationPreferenceDAO preferenceDAO;

    @Override
    public void init() throws ServletException {
        recommendationDAO = new RecommendationDAO();
        preferenceDAO = new RecommendationPreferenceDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("user");

        if (user == null || user.getUserID() == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        RecommendationPreference preference = preferenceDAO.getPreferencesByUserID(user.getUserID());

        if (preference != null) {
            List<Recipe> recommendations = recommendationDAO.getRecommendedRecipes(user.getUserID());
            request.setAttribute("recommendations", recommendations);
        }

        request.setAttribute("preference", preference);
        request.getRequestDispatcher("/user/recommendation.jsp").forward(request, response);
    }
}
