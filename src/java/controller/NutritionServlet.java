/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.RecipeNutrientDAO;
import model.RecipeNutrient;
import dao.RecipeDAO;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Recipe;
import model.User;

public class NutritionServlet extends HttpServlet {

    private RecipeNutrientDAO nutrientDao = new RecipeNutrientDAO();
    private RecipeDAO recipeDao = new RecipeDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        User loggedInUser
                = requireLogin(request, response);

        if (loggedInUser == null) {
            return;
        }

        String action
                = request.getParameter("action");

        if (action == null) {
            showNutritionHome(request, response);
            return;
        }

        switch (action) {

            case "home":
                showNutritionHome(request, response);
                break;

            case "searchRecipes":
                handleNutritionSearch(request, response, loggedInUser);
                break;

            case "evaluate":
                handleNutritionEvaluation(request, response, loggedInUser);
                break;

            default:
                showNutritionHome(request, response);
                break;
        }
    }

    private void showNutritionHome(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session
                = request.getSession(false);

        User user
                = (User) session.getAttribute("user");

        request.setAttribute(
                "searchResults",
                recipeDao.getRecipesByUser(
                        user.getUserID()));

        request.getRequestDispatcher(
                "/user/nutritionEvaluation.jsp")
                .forward(request, response);
    }

    private void handleNutritionSearch(HttpServletRequest request, HttpServletResponse response, User loggedInUser)
            throws ServletException, IOException {

        String keyword = request.getParameter("q");
        if (keyword != null) {
            keyword = keyword.trim();
        }

        List<Recipe> recipes;
        HttpSession session = request.getSession(false);
        User user
                = (User) session.getAttribute("user");

        if (keyword != null && !keyword.isEmpty()) {

            recipes
                    = recipeDao.searchByNameAndUser(
                            keyword, user.getUserID());
        } else {
            recipes = recipeDao.getRecipesByUser(user.getUserID());
        }

        request.setAttribute("searchKeyword", keyword);
        request.setAttribute("searchResults", recipes);
        request.getRequestDispatcher("/user/nutritionEvaluation.jsp").forward(request, response);
    }

    private void handleNutritionEvaluation(
            HttpServletRequest request,
            HttpServletResponse response,
            User loggedInUser)
            throws ServletException, IOException {

        try {

            int recipeId = getRecipeId(request);

            Recipe recipe = recipeDao.getRecipeById(recipeId);

            if (recipe == null) {

                request.setAttribute("errorMessage", "Recipe not found.");

                showNutritionHome(request, response);
                return;
            }

            if (!isRecipeOwner(recipe, loggedInUser)) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            List<RecipeNutrient> nutrients = nutrientDao.getNutrientsByRecipe(recipeId);

            request.setAttribute("recipe", recipe);

            request.setAttribute("nutrients", nutrients);

            request.getRequestDispatcher("/user/nutritionEvaluation.jsp").forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            request.setAttribute("errorMessage", "Failed to load nutrition information.");

            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }

    private User requireLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User loggedInUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (loggedInUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }

        return loggedInUser;
    }

    private int getRecipeId(HttpServletRequest request) {

        String recipeIdParam
                = request.getParameter("recipeID");

        if (recipeIdParam == null
                || recipeIdParam.trim().isEmpty()) {

            recipeIdParam
                    = request.getParameter("recipeId");
        }

        if (recipeIdParam == null
                || recipeIdParam.trim().isEmpty()) {

            recipeIdParam
                    = request.getParameter("id");
        }

        return Integer.parseInt(recipeIdParam);
    }

    private boolean isRecipeOwner(Recipe recipe, User loggedInUser) {
        return recipe != null
                && loggedInUser != null
                && recipe.getUserID() != null
                && recipe.getUserID().equals(loggedInUser.getUserID());
    }
}
