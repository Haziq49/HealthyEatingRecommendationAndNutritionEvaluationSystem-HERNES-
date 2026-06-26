/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
/**
 *
 * @author haziq
 */
package dao;

import model.IngredientNutrient;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

public class IngredientNutrientDAO {

    public void saveOrUpdateNutrient(
            IngredientNutrient nutrient) {

        try {

            Connection conn
                    = DBConnection.getConnection();

            String checkSql
                    = "SELECT IngredientNutrientID "
                    + "FROM IngredientNutrient "
                    + "WHERE IngredientID=? "
                    + "AND SubNutrientID=?";

            PreparedStatement checkPs
                    = conn.prepareStatement(checkSql);

            checkPs.setInt(
                    1,
                    nutrient.getIngredientID());

            checkPs.setInt(
                    2,
                    nutrient.getSubNutrientID());

            ResultSet rs
                    = checkPs.executeQuery();

            if (rs.next()) {

                String updateSql
                        = "UPDATE IngredientNutrient "
                        + "SET ValuePer100g=? "
                        + "WHERE IngredientID=? "
                        + "AND SubNutrientID=?";

                PreparedStatement ps
                        = conn.prepareStatement(updateSql);

                ps.setDouble(
                        1,
                        nutrient.getValuePer100g());

                ps.setInt(
                        2,
                        nutrient.getIngredientID());

                ps.setInt(
                        3,
                        nutrient.getSubNutrientID());

                ps.executeUpdate();

            } else {

                String insertSql
                        = "INSERT INTO IngredientNutrient "
                        + "(IngredientID, "
                        + "SubNutrientID, "
                        + "ValuePer100g) "
                        + "VALUES (?, ?, ?)";

                PreparedStatement ps
                        = conn.prepareStatement(insertSql);

                ps.setInt(
                        1,
                        nutrient.getIngredientID());

                ps.setInt(
                        2,
                        nutrient.getSubNutrientID());

                ps.setDouble(
                        3,
                        nutrient.getValuePer100g());

                ps.executeUpdate();
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public List<IngredientNutrient> getNutrientsByIngredient(int ingredientID) {

        List<IngredientNutrient> list = new ArrayList<>();

        try {

            Connection conn = DBConnection.getConnection();

            String sql
                    = "SELECT inut.*, "
                    + "sn.SubNutrientName, "
                    + "sn.Unit "
                    + "FROM ingredientnutrient inut "
                    + "JOIN SubNutrient sn "
                    + "ON inut.SubNutrientID = sn.SubNutrientID "
                    + "WHERE IngredientID=?";

            PreparedStatement ps = conn.prepareStatement(sql);

            ps.setInt(1, ingredientID);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {

                IngredientNutrient n
                        = new IngredientNutrient();

                n.setIngredientNutrientID(rs.getInt("IngredientNutrientID"));
                n.setIngredientID(rs.getInt("IngredientID"));
                n.setSubNutrientID(rs.getInt("SubNutrientID"));
                n.setValuePer100g(rs.getDouble("ValuePer100g"));
                n.setSubNutrientName(rs.getString("SubNutrientName"));
                n.setUnit(rs.getString("Unit"));
                list.add(n);
            }
            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    public boolean hasNutrientData(int ingredientID) {

        boolean exists = false;

        try {

            Connection conn = DBConnection.getConnection();

            String sql = "SELECT COUNT(*) " + "FROM ingredientnutrient " + "WHERE IngredientID=?";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ingredientID);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                exists
                        = rs.getInt(1) > 0;
            }

            conn.close();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return exists;
    }

    public Map<Integer, Double>
            getNutrientValuesByIngredient(
                    int ingredientID) {

        Map<Integer, Double> values
                = new HashMap<>();

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT SubNutrientID, ValuePer100g "
                    + "FROM ingredientnutrient "
                    + "WHERE IngredientID=?";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ps.setInt(1, ingredientID);

            ResultSet rs
                    = ps.executeQuery();

            while (rs.next()) {

                values.put(
                        rs.getInt("SubNutrientID"),
                        rs.getDouble("ValuePer100g"));
            }

            conn.close();

        } catch (Exception e) {

            e.printStackTrace();
        }

        return values;
    }
}
