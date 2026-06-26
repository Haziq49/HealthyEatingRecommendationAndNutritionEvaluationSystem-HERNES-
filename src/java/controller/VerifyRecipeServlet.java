package controller;

import dao.RecipeVerificationDAO;
import model.Recipe;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/VerifyRecipeServlet")
public class VerifyRecipeServlet extends HttpServlet {

    private final RecipeVerificationDAO verificationDAO = new RecipeVerificationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !user.getRole().equalsIgnoreCase("nutrition_expert")) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            List<Recipe> pendingRecipes = verificationDAO.getPendingRecipes();
            request.setAttribute("pendingRecipes", pendingRecipes);

            request.getRequestDispatcher("/nutrition/verifyRecipes.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error loading pending recipes.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !user.getRole().equalsIgnoreCase("nutrition_expert")) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            String recipeIdStr = request.getParameter("recipeID");
            String action = request.getParameter("action"); // 'verify' or 'reject'

            if (recipeIdStr != null && !recipeIdStr.isEmpty() && action != null) {
                int recipeId = Integer.parseInt(recipeIdStr);
                String feedback = request.getParameter("feedback");

                if (action.equalsIgnoreCase("verify")) {
                    verificationDAO.updateRecipeStatus(recipeId, "Verified");
                } else if (action.equalsIgnoreCase("reject")) {
                    verificationDAO.updateRecipeStatus(recipeId, "Rejected", feedback);
                }
            }

            response.sendRedirect(request.getContextPath() + "/VerifyRecipeServlet");

        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("Error updating recipe status.", e);
        }
    }
}
