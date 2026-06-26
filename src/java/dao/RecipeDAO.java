/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

/**
 *
 * @author haziq
 */
import model.Recipe;
import util.DBConnection;
import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Ingredient;
import model.IngredientItem;

public class RecipeDAO {

    /**
     * Insert recipe (recipeID is AUTO_INCREMENT). Returns generated recipeID if
     * success, otherwise -1.
     */
    public int addRecipe(Recipe r) {
        String sql = "INSERT INTO recipe\n"
                + "(RecipeName, Instructions, dietaryGoal,\n"
                + " preferenceType, preferredCuisine,\n"
                + " mealType, UserID)\n"
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);) {

            ps.setString(1, r.getRecipeName());
            ps.setString(2, r.getInstruction());
            ps.setString(3, r.getDietaryGoal());
            ps.setString(4, r.getPreferenceType());
            ps.setString(5, r.getPreferredCuisine());
            ps.setString(6, r.getMealType());
            ps.setString(7, r.getUserID());

            int affected = ps.executeUpdate();
            if (affected == 0) {
                return -1;
            }

            // get generated id
            try ( ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
            return -1;

        } catch (SQLException e) {
            e.printStackTrace();
            return -1;
        }
    }

    public List<Recipe> getAllRecipes() {
        List<Recipe> list = new ArrayList<>();
        String sql = "SELECT recipeID, RecipeName, Instructions, dietaryGoal, preferenceType, preferredCuisine, mealType, UserID, verificationStatus, verificationFeedback "
                + "FROM recipe ORDER BY recipeID DESC";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql);  ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRecipe(rs));
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Recipe getRecipeById(int recipeID) {
        String sql = "SELECT recipeID, RecipeName, Instructions, dietaryGoal, preferenceType, preferredCuisine, mealType, UserID, verificationStatus, verificationFeedback "
                + "FROM recipe WHERE recipeID = ?";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, recipeID);

            try ( ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRecipe(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateRecipe(Recipe r) {
        String sql = "UPDATE recipe SET RecipeName = ?, Instructions = ?, DietaryGoal = ?, "
                + "PreferenceType = ?, PreferredCuisine = ?, MealType = ? WHERE recipeID = ?";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, r.getRecipeName());
            ps.setString(2, r.getInstruction());
            ps.setString(3, r.getDietaryGoal());
            ps.setString(4, r.getPreferenceType());
            ps.setString(5, r.getPreferredCuisine());
            ps.setString(6, r.getMealType());
            ps.setInt(7, r.getRecipeID());

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteRecipe(int recipeID) {
        String sql = "DELETE FROM recipe WHERE recipeID = ?";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, recipeID);
            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Optional: search recipes by name (used by your dashboard search box).
     */
    public List<Recipe> searchByNameAndUser(String keyword, String userID) {
        List<Recipe> list = new ArrayList<>();
        String sql = "SELECT *\n"
                + "FROM recipe\n"
                + "WHERE userID = ?\n"
                + "AND RecipeName LIKE ?"
                + "ORDER BY recipeID DESC";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, userID);
            ps.setString(2, "%" + keyword + "%");

            try ( ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRecipe(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public int findIngredientIdByName(String name) {
        // Match by visible ingredient name only.
        // Using normalized_name here can cause edits to "snap" to a different
        // existing ingredient display name (appears as if edit did not persist).
        String sql = "SELECT IngredientID FROM ingredient "
                + "WHERE LOWER(TRIM(IngredientName)) = LOWER(TRIM(?))";
        try ( Connection conn = DBConnection.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            try ( ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("IngredientID");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int insertIngredient(String name) {
        String sql = "INSERT INTO ingredient (IngredientName, normalized_name) VALUES (?, ?)";
        try ( Connection conn = DBConnection.getConnection();  PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, name);
            ps.setString(2, normalizeIngredientName(name));
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try ( ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            try {
                java.nio.file.Files.write(java.nio.file.Paths.get("c:\\Users\\haziq\\OneDrive\\Documents\\NetBeansProjects\\PITA\\error.txt"), (e.toString() + " - " + e.getMessage()).getBytes());
            } catch (Exception ex) {
            }
            e.printStackTrace();
        }
        return 0;
    }

    public boolean insertRecipeIngredient(int recipeId, int ingredientId, String quantity, String unit) {
        String sql = "INSERT INTO recipeingredient (RecipeID, IngredientID, Quantity, Unit) VALUES (?, ?, ?, ?)";
        try ( Connection conn = DBConnection.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recipeId);
            ps.setInt(2, ingredientId);

            if (quantity == null || quantity.trim().isEmpty()) {
                ps.setBigDecimal(3, new BigDecimal("1.0"));
            } else {
                try {
                    ps.setBigDecimal(3, new BigDecimal(quantity.trim()));
                } catch (NumberFormatException nfe) {
                    ps.setBigDecimal(3, new BigDecimal("1.0"));
                }
            }

            if (unit == null || unit.isEmpty()) {
                ps.setString(4, "");
            } else {
                ps.setString(4, unit);
            }

            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<IngredientItem> getIngredientsByRecipeId(int recipeID) {
        List<IngredientItem> list = new ArrayList<>();

        String sql
                = "SELECT ri.IngredientID AS ingredientID, "
                + "       i.IngredientName AS ingredientName, "
                + "       ri.Quantity AS quantity, "
                + "       ri.Unit AS unit, "
                + "       inut.ValuePer100g AS calories "
                + "FROM recipeingredient ri "
                + "JOIN ingredient i ON i.IngredientID = ri.IngredientID "
                + "LEFT JOIN ingredientnutrient inut ON i.IngredientID = inut.IngredientID "
                + "   AND inut.SubNutrientID IN (SELECT SubNutrientID FROM subnutrient WHERE SubNutrientName LIKE '%Energy%' OR SubNutrientName LIKE '%Calorie%') "
                + "WHERE ri.RecipeID = ?";

        try ( Connection conn = DBConnection.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, recipeID);

            try ( ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    IngredientItem item = new IngredientItem();
                    item.setIngredientID(rs.getInt("ingredientID"));
                    item.setIngredientName(rs.getString("ingredientName"));
                    item.setQuantity(rs.getString("quantity"));
                    item.setUnit(rs.getString("unit"));

                    double cals = rs.getDouble("calories");
                    if (!rs.wasNull()) {
                        item.setCaloriesPer100g(cals);
                    }

                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Ingredient> getAllIngredients() {
        List<Ingredient> list = new ArrayList<>();
        String sql = "SELECT IngredientID, IngredientName "
                + "FROM ingredient ORDER BY IngredientName";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql);  ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Ingredient ingredient = new Ingredient();
                ingredient.setIngredientId(rs.getInt("IngredientID"));
                ingredient.setIngredientName(rs.getString("IngredientName"));
                list.add(ingredient);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public List<Recipe> getRecipesByUser(String userID) {
        List<Recipe> list = new ArrayList<>();
        String sql = "SELECT * "
                + "FROM recipe "
                + "WHERE userID = ? "
                + "ORDER BY recipeID DESC";

        try ( Connection con = DBConnection.getConnection();  PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, userID);

            try ( ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRecipe(rs));
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean deleteRecipeIngredients(int recipeId) {
        String sql = "DELETE FROM recipeingredient WHERE RecipeID = ?";

        try ( Connection conn = DBConnection.getConnection();  PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, recipeId);
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    private String normalizeIngredientName(String name) {
        if (name == null) {
            return null;
        }
        return name.trim().toLowerCase();
    }

    public List<Recipe> getRecommendedRecipes(String userID) {
        return new RecommendationDAO().getRecommendedRecipes(userID);
    }

    private Recipe mapRecipe(ResultSet rs) throws SQLException {
        Recipe r = new Recipe();
        r.setRecipeID(rs.getInt("recipeID"));
        r.setRecipeName(rs.getString("RecipeName"));
        r.setInstruction(rs.getString("Instructions"));
        r.setDietaryGoal(rs.getString("DietaryGoal"));
        r.setPreferenceType(rs.getString("PreferenceType"));
        r.setPreferredCuisine(rs.getString("PreferredCuisine"));
        r.setMealType(rs.getString("MealType"));
        r.setUserID(rs.getString("userID"));
        r.setVerificationStatus(rs.getString("verificationStatus"));
        r.setVerificationFeedback(rs.getString("verificationFeedback"));

        return r;
    }

}
