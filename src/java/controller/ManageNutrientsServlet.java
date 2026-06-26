/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.RecipeDAO;
import dao.RecipeNutrientDAO;
import model.Recipe;
import model.RecipeNutrient;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ManageNutrientsServlet")
public class ManageNutrientsServlet extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            RecipeDAO recipeDAO
                    = new RecipeDAO();

            RecipeNutrientDAO nutrientDAO
                    = new RecipeNutrientDAO();

            List<Recipe> recipes
                    = recipeDAO.getAllRecipes();

            request.setAttribute(
                    "recipes",
                    recipes);

            String recipeIDParam
                    = request.getParameter(
                            "recipeID");

            if (recipeIDParam != null
                    && !recipeIDParam.isEmpty()) {

                int recipeID
                        = Integer.parseInt(
                                recipeIDParam);

                List<RecipeNutrient> nutrients
                        = nutrientDAO.getNutrientsByRecipe(
                                recipeID);

                request.setAttribute(
                        "selectedRecipeID",
                        recipeID);

                request.setAttribute(
                        "nutrients",
                        nutrients);
            }

            request.getRequestDispatcher(
                    "/nutrition/manageNutrients.jsp")
                    .forward(
                            request,
                            response);

        } catch (Exception e) {

            throw new ServletException(e);
        }
    }
}
