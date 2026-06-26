/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */

package controller;

import dao.RecipeNutrientDAO;
import model.RecipeNutrient;
import model.User;

import java.io.IOException;
import java.util.Enumeration;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/SaveRecipeNutrientServlet")
public class SaveRecipeNutrientServlet extends HttpServlet {

    private RecipeNutrientDAO dao = new RecipeNutrientDAO();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("SaveRecipeNutrientServlet called");
        
        HttpSession session =
                request.getSession(false);

        User user = (User) session.getAttribute("user");

        // FIXED HERE
        String enteredBy = String.valueOf(user.getUserID());

        int recipeId = Integer.parseInt(request.getParameter("recipeId"));
        System.out.println("Selected Recipe ID = " + recipeId);

        Enumeration<String> parameterNames = request.getParameterNames();

        while(parameterNames.hasMoreElements()){

            String paramName = parameterNames.nextElement();

            // SKIP recipeId
            if(paramName.equals("recipeId")){
                continue;
            }

            String value =
                    request.getParameter(paramName);

            // SKIP EMPTY FIELD
            if(value == null ||
               value.trim().isEmpty()){

                continue;
            }

            double nutrientValue = Double.parseDouble(value);

            RecipeNutrient nutrient = new RecipeNutrient();

            nutrient.setRecipeId(recipeId);

            nutrient.setSubNutrientID(Integer.parseInt(paramName));

            nutrient.setNutrientValue(nutrientValue);

            nutrient.setEnteredBy(enteredBy);

            // DEBUG
            System.out.println(
                    "Saving: "
                    + paramName
                    + " = "
                    + nutrientValue);

            dao.saveOrUpdateNutrient(nutrient);
        }

        // VERIFY RECIPE
        dao.verifyRecipe(recipeId);

        response.sendRedirect(
                request.getContextPath()
                + "/nutrition/manageNutrients.jsp");
    }
}