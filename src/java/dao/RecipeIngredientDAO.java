/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

/**
 *
 * @author haziq
 */
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;
import model.Ingredient;

public class RecipeIngredientDAO {

    public List<Ingredient> getByRecipeId(int recipeId) {

        List<Ingredient> list = new ArrayList<>();

        String sql = "SELECT i.IngredientID, "
                + "i.IngredientName, "
                + "ri.Quantity, "
                + "ri.Unit "
                + "FROM recipeingredient ri "
                + "JOIN ingredient i "
                + "ON ri.IngredientID = i.IngredientID "
                + "WHERE ri.recipeID = ?";

        try ( Connection conn = DBConnection.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, recipeId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                Ingredient ing = new Ingredient();

                ing.setIngredientId(rs.getInt("IngredientID"));
                ing.setIngredientName(rs.getString("IngredientName"));
                ing.setQuantity(rs.getDouble("Quantity"));
                ing.setUnit(rs.getString("Unit"));
                list.add(ing);
            }

        } catch (Exception e) {

            e.printStackTrace();
        }

        return list;
    }

    public List<Ingredient> getAllIngredients() {

        List<Ingredient> list
                = new ArrayList<>();

        String sql
                = "SELECT IngredientID, IngredientName "
                + "FROM ingredient "
                + "ORDER BY IngredientName";

        try ( Connection conn
                = DBConnection.getConnection();  PreparedStatement ps
                = conn.prepareStatement(sql);  ResultSet rs
                = ps.executeQuery()) {

            while (rs.next()) {

                Ingredient ingredient
                        = new Ingredient();

                ingredient.setIngredientId(
                        rs.getInt("IngredientID"));

                ingredient.setIngredientName(
                        rs.getString("IngredientName"));

                list.add(ingredient);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }
}
