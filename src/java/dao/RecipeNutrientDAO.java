/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import model.RecipeNutrient;
import util.DBConnection;
import java.util.HashMap;
import java.util.Map;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RecipeNutrientDAO {

    // =========================
    // SAVE OR UPDATE NUTRIENT
    // =========================
    public void saveOrUpdateNutrient(
            RecipeNutrient nutrient) {

        try {

            Connection conn = DBConnection.getConnection();

            // CHECK EXISTING RECORD
            String checkSql
                    = "SELECT * FROM recipenutrient "
                    + "WHERE recipeID=? "
                    + "AND SubNutrientID=?";

            PreparedStatement checkPs = conn.prepareStatement(checkSql);

            checkPs.setInt(1, nutrient.getRecipeId());

            checkPs.setInt(2, nutrient.getSubNutrientID());

            ResultSet rs = checkPs.executeQuery();

            // =========================
            // UPDATE
            // =========================
            if (rs.next()) {

                String updateSql
                        = "UPDATE recipenutrient "
                        + "SET nutrientValue=?, "
                        + "enteredBy=?, "
                        + "updatedAt=NOW() "
                        + "WHERE recipeID=? "
                        + "AND SubNutrientID=?";

                PreparedStatement updatePs = conn.prepareStatement(updateSql);

                updatePs.setDouble(1, nutrient.getNutrientValue());

                updatePs.setString(2, nutrient.getEnteredBy());

                updatePs.setInt(3, nutrient.getRecipeId());

                updatePs.setInt(4, nutrient.getSubNutrientID());

                updatePs.executeUpdate();

            } // =========================
            // INSERT
            // =========================
            else {

                String insertSql
                        = "INSERT INTO recipenutrient("
                        + "recipeID, "
                        + "SubNutrientID, "
                        + "nutrientValue, "
                        + "enteredBy) "
                        + "VALUES(?,?,?,?)";

                PreparedStatement insertPs = conn.prepareStatement(insertSql);

                insertPs.setInt(1, nutrient.getRecipeId());

                insertPs.setInt(2, nutrient.getSubNutrientID());

                insertPs.setDouble(3, nutrient.getNutrientValue());

                insertPs.setString(4, nutrient.getEnteredBy());

                insertPs.executeUpdate();
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // =========================
    // GET NUTRIENTS BY RECIPE
    // =========================
    public List<RecipeNutrient> getNutrientsByRecipe(int recipeId) {

        List<RecipeNutrient> list
                = new ArrayList<>();

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT rn.*, "
                    + "sn.SubNutrientName, "
                    + "sn.Unit, "
                    + "n.NutrientID, "
                    + "n.NutrientName "
                    + "FROM recipenutrient rn "
                    + "JOIN SubNutrient sn "
                    + "ON rn.SubNutrientID = sn.SubNutrientID "
                    + "JOIN Nutrient n "
                    + "ON sn.NutrientID = n.NutrientID "
                    + "WHERE rn.RecipeID=? "
                    + "ORDER BY n.NutrientID, sn.SubNutrientID";

            PreparedStatement ps = conn.prepareStatement(sql);

            ps.setInt(1, recipeId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                RecipeNutrient nutrient = new RecipeNutrient();

                nutrient.setRecipeNutrientId(rs.getInt("recipeNutrientID"));

                nutrient.setRecipeId(rs.getInt("recipeID"));

                nutrient.setSubNutrientID(rs.getInt("SubNutrientID"));

                nutrient.setSubNutrientName(rs.getString("SubNutrientName"));

                nutrient.setNutrientName(rs.getString("NutrientName"));

                nutrient.setUnit(rs.getString("Unit"));

                nutrient.setNutrientValue(rs.getDouble("nutrientValue"));

                nutrient.setEnteredBy(rs.getString("enteredBy"));

                nutrient.setUpdatedAt(rs.getTimestamp("updatedAt"));

                list.add(nutrient);
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // =========================
    // DELETE NUTRIENT
    // =========================
    public void deleteNutrient(
            int recipeNutrientId) {

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "DELETE FROM recipenutrient "
                    + "WHERE recipeNutrientID=?";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, recipeNutrientId);

            ps.executeUpdate();

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // =========================
    // VERIFY RECIPE
    // =========================
    public void verifyRecipe(int recipeId) {

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "UPDATE recipe "
                    + "SET verificationStatus='Verified' "
                    + "WHERE recipeID=?";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, recipeId);

            ps.executeUpdate();

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // =========================
    // REJECT RECIPE
    // =========================
    public void rejectRecipe(int recipeId) {

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "UPDATE recipe "
                    + "SET verificationStatus='Rejected' "
                    + "WHERE recipeID=?";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, recipeId);

            ps.executeUpdate();

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // =========================
    // CHECK EXISTENCE
    // =========================
    public boolean nutrientExists(
            int recipeId,
            int subNutrientID) {

        boolean exists = false;

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT * FROM recipenutrient "
                    + "WHERE recipeID=? "
                    + "AND SubNutrientID=?";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, recipeId);
            ps.setInt(2, subNutrientID);

            ResultSet rs = ps.executeQuery();

            exists = rs.next();

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return exists;
    }

    public List<RecipeNutrient> getRecipeNutritionDetails(int recipeId) {

        List<RecipeNutrient> list = new ArrayList<>();

        try {

            Connection conn = DBConnection.getConnection();

            String sql
                    = "SELECT rn.*, "
                    + "sn.SubNutrientName, "
                    + "sn.Unit, "
                    + "n.NutrientName "
                    + "FROM recipenutrient rn "
                    + "JOIN SubNutrient sn "
                    + "ON rn.SubNutrientID = sn.SubNutrientID "
                    + "JOIN Nutrient n "
                    + "ON sn.NutrientID = n.NutrientID "
                    + "WHERE rn.recipeID = ? "
                    + "ORDER BY n.NutrientID, sn.SubNutrientName";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, recipeId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                RecipeNutrient nutrient
                        = new RecipeNutrient();

                nutrient.setRecipeId(
                        rs.getInt("RecipeID"));

                nutrient.setSubNutrientID(
                        rs.getInt("SubNutrientID"));

                nutrient.setSubNutrientName(
                        rs.getString("SubNutrientName"));

                nutrient.setUnit(
                        rs.getString("Unit"));

                nutrient.setNutrientValue(
                        rs.getDouble("NutrientValue"));

                list.add(nutrient);
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean allIngredientsHaveNutrients(
            int recipeID) {

        boolean complete = true;

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT ri.IngredientID "
                    + "FROM recipeingredient ri "
                    + "LEFT JOIN ingredientnutrient inut "
                    + "ON ri.IngredientID = inut.IngredientID "
                    + "WHERE ri.recipeID = ? "
                    + "GROUP BY ri.IngredientID "
                    + "HAVING COUNT(inut.IngredientID) = 0";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, recipeID);

            ResultSet rs
                    = ps.executeQuery();

            // If any ingredient has no nutrient data,
            // the query will return rows.
            if (rs.next()) {

                complete = false;
            }

            rs.close();
            ps.close();
            conn.close();

        } catch (Exception e) {

            e.printStackTrace();
            complete = false;
        }

        return complete;
    }

    public void calculateRecipeNutrition(int recipeID, String enteredBy) {

        try {

            Connection conn = DBConnection.getConnection();

            // Store totals by SubNutrientID
            Map<Integer, Double> nutrientTotals = new HashMap<>();

            System.out.println("Calculating recipe " + recipeID);

            // Get ingredients in recipe
            String ingredientSql = "SELECT IngredientID, Quantity, Unit " + "FROM recipeingredient " + "WHERE recipeID=?";

            PreparedStatement ingredientPs = conn.prepareStatement(ingredientSql);

            ingredientPs.setInt(1, recipeID);

            ResultSet ingredientRs = ingredientPs.executeQuery();

            while (ingredientRs.next()) {

                int ingredientID = ingredientRs.getInt("IngredientID");
                double quantity = ingredientRs.getDouble("Quantity");
                String unit = ingredientRs.getString("Unit");

                if ("kg".equalsIgnoreCase(unit)) {
                    quantity = quantity * 1000;
                }

                System.out.println(
                        "Ingredient="
                        + ingredientID
                        + " Quantity="
                        + quantity
                        + " Unit="
                        + unit);

                // Get nutrient values for ingredient
                String nutrientSql
                        = "SELECT SubNutrientID, "
                        + "ValuePer100g "
                        + "FROM ingredientnutrient "
                        + "WHERE IngredientID=?";

                PreparedStatement nutrientPs = conn.prepareStatement(nutrientSql);

                nutrientPs.setInt(1, ingredientID);

                ResultSet nutrientRs = nutrientPs.executeQuery();

                while (nutrientRs.next()) {

                    int subNutrientID = nutrientRs.getInt("SubNutrientID");
                    double valuePer100g = nutrientRs.getDouble("ValuePer100g");

                    System.out.println(
                            "SubNutrientID="
                            + subNutrientID
                            + " ValuePer100g="
                            + valuePer100g);

                    // Formula
                    double contribution
                            = (quantity / 100.0)
                            * valuePer100g;

                    System.out.println(
                            "Contribution="
                            + contribution);

                    // Add to total
                    nutrientTotals.put(
                            subNutrientID,
                            nutrientTotals.getOrDefault(
                                    subNutrientID,
                                    0.0)
                            + contribution);
                }

                nutrientRs.close();
                nutrientPs.close();
            }

            ingredientRs.close();
            ingredientPs.close();

            // Save totals into RecipeNutrient
            for (Map.Entry<Integer, Double> entry
                    : nutrientTotals.entrySet()) {

                RecipeNutrient nutrient
                        = new RecipeNutrient();

                nutrient.setRecipeId(
                        recipeID);

                nutrient.setSubNutrientID(
                        entry.getKey());

                nutrient.setNutrientValue(
                        entry.getValue());

                nutrient.setEnteredBy(
                        enteredBy);

                System.out.println(
                        "Saving SubNutrientID="
                        + entry.getKey()
                        + " Total="
                        + entry.getValue());

                saveOrUpdateNutrient(
                        nutrient);
            }

            conn.close();

        } catch (Exception e) {

            e.printStackTrace();
        }
    }
}
