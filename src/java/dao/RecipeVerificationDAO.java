/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */

package dao;

import model.Recipe;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RecipeVerificationDAO {

    // =========================
    // GET PENDING RECIPES
    // =========================

    public List<Recipe> getPendingRecipes(){

        List<Recipe> list = new ArrayList<>();

        try{

            Connection conn =
                    DBConnection.getConnection();

            String sql =
                    "SELECT * FROM recipe " +
                    "WHERE verificationStatus='Pending'";

            PreparedStatement ps =
                    conn.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            while(rs.next()){

                Recipe recipe = new Recipe();

                recipe.setRecipeID(
                        rs.getInt("recipeID"));

                recipe.setRecipeName(
                        rs.getString("RecipeName"));

                recipe.setInstruction(
                        rs.getString("Instructions"));

                recipe.setVerificationStatus(
                        rs.getString("verificationStatus"));

                list.add(recipe);
            }

            conn.close();

        }catch(Exception e){
            e.printStackTrace();
        }

        return list;
    }

    // =========================
    // UPDATE STATUS
    // =========================

    public void updateRecipeStatus(int recipeId, String status) {
        updateRecipeStatus(recipeId, status, null);
    }

    public void updateRecipeStatus(int recipeId, String status, String feedback) {
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "UPDATE recipe SET verificationStatus=?, verificationFeedback=? WHERE recipeID=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setString(2, feedback);
            ps.setInt(3, recipeId);
            ps.executeUpdate();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}