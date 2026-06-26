/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.RecipeDAO;
import dao.RecipeIngredientDAO;
import model.Recipe;
import model.Ingredient;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ManageIngredientNutrientsServlet")
public class ManageIngredientNutrientsServlet
        extends HttpServlet {

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            RecipeDAO recipeDAO =
                    new RecipeDAO();

            List<Recipe> recipes =
                    recipeDAO.getAllRecipes();

            request.setAttribute(
                    "recipes",
                    recipes);

            String recipeIDParam =
                    request.getParameter(
                            "recipeID");

            if(recipeIDParam != null &&
               !recipeIDParam.isEmpty()) {

                int recipeID =
                        Integer.parseInt(
                                recipeIDParam);

                RecipeIngredientDAO ingredientDAO =
                        new RecipeIngredientDAO();

                List<Ingredient> ingredientList =
                        ingredientDAO.getByRecipeId(
                                recipeID);

                request.setAttribute(
                        "ingredientList",
                        ingredientList);

                request.setAttribute(
                        "selectedRecipeID",
                        recipeID);
            }

            request.getRequestDispatcher(
                    "/nutrition/manageIngredientNutrients.jsp")
                    .forward(
                            request,
                            response);

        } catch(Exception e) {

            e.printStackTrace();
        }
    }
}
