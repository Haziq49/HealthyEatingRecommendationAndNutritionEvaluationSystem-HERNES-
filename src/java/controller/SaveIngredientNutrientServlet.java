/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.IngredientNutrientDAO;
import model.IngredientNutrient;
import model.Recipe;
import dao.RecipeNutrientDAO;

import java.io.IOException;
import java.util.Enumeration;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/SaveIngredientNutrientServlet")
public class SaveIngredientNutrientServlet
        extends HttpServlet {

    private IngredientNutrientDAO dao = new IngredientNutrientDAO();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException,
            IOException {

        try {

            int ingredientID = Integer.parseInt(request.getParameter("ingredientID"));

            int recipeID = Integer.parseInt(request.getParameter("recipeID"));

            Enumeration<String> params
                    = request.getParameterNames();

            while (params.hasMoreElements()) {

                String paramName
                        = params.nextElement();

                if (paramName.equals("ingredientID")
                        || paramName.equals("recipeID")) {

                    continue;
                }

                String value
                        = request.getParameter(
                                paramName);

                if (value == null
                        || value.trim().isEmpty()) {

                    continue;
                }

                double nutrientValue
                        = Double.parseDouble(
                                value);

                IngredientNutrient nutrient
                        = new IngredientNutrient();

                nutrient.setIngredientID(
                        ingredientID);

                nutrient.setSubNutrientID(
                        Integer.parseInt(
                                paramName));

                nutrient.setValuePer100g(
                        nutrientValue);

                dao.saveOrUpdateNutrient(
                        nutrient);
            }

            RecipeNutrientDAO recipeNutrientDAO = new RecipeNutrientDAO();

            if (recipeNutrientDAO.allIngredientsHaveNutrients(recipeID)) {

                HttpSession session = request.getSession(false);

                String enteredBy = "Nutrition Expert";

                if (session != null && session.getAttribute("userID") != null) {

                    enteredBy = session.getAttribute("userID").toString();
                }

                recipeNutrientDAO.calculateRecipeNutrition(recipeID, enteredBy);
                System.out.println("Recipe nutrient calculation completed.");

            }

            RecipeNutrientDAO recipeDAO
                    = new RecipeNutrientDAO();

            System.out.println("FORCING CALCULATION");

            recipeDAO.calculateRecipeNutrition(recipeID, "Nutrition Expert");

            response.sendRedirect(request.getContextPath() + "/ManageIngredientNutrientsServlet?recipeID=" + recipeID + "&success=saved");
            
        } catch (Exception e) {

            e.printStackTrace();

            throw new ServletException(e);
        }
    }
}
