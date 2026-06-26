package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import model.RecommendationPreference;
import util.DBConnection;

public class RecommendationPreferenceDAO {

    Connection conn;
    PreparedStatement ps;
    ResultSet rs;

    // INSERT USER PREFERENCES
    public boolean savePreferences(RecommendationPreference pref) {

        boolean status = false;

        try {

            conn = DBConnection.getConnection();

            String sql =
                "INSERT INTO recommendation_preferences "
              + "(UserID, DietaryGoal, PreferenceType, "
              + "PreferredCuisine, MealType, Allergies, "
              + "ActivityLevel, Age, Height, Weight, "
              + "Gender) "
              + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            ps = conn.prepareStatement(sql);

            ps.setString(1, pref.getUserID());
            ps.setString(2, pref.getDietaryGoal());
            ps.setString(3, pref.getPreferenceType());
            ps.setString(4, pref.getPreferredCuisine());
            ps.setString(5, pref.getMealType());
            ps.setString(6, pref.getAllergies());
            ps.setString(7, pref.getActivityLevel());
            ps.setInt(8, pref.getAge());
            ps.setDouble(9, pref.getHeight());
            ps.setDouble(10, pref.getWeight());
            ps.setString(11, pref.getGender());

            int row = ps.executeUpdate();

            if (row > 0) {
                status = true;
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return status;
    }

    // GET USER PREFERENCES BY USER ID
    public RecommendationPreference getPreferencesByUserID(String userID) {

        RecommendationPreference pref = null;

        try {

            conn = DBConnection.getConnection();

            String sql =
                "SELECT * "
              + "FROM recommendation_preferences "
              + "WHERE UserID = ? "
              + "ORDER BY PreferenceID DESC "
              + "LIMIT 1";

            ps = conn.prepareStatement(sql);

            ps.setString(1, userID);

            rs = ps.executeQuery();

            if (rs.next()) {

                pref = new RecommendationPreference();

                pref.setPreferenceID(
                        rs.getInt("PreferenceID")
                );

                pref.setUserID(
                        rs.getString("UserID")
                );

                pref.setDietaryGoal(
                        rs.getString("DietaryGoal")
                );

                pref.setPreferenceType(
                        rs.getString("PreferenceType")
                );

                pref.setPreferredCuisine(
                        rs.getString("PreferredCuisine")
                );

                pref.setMealType(
                        rs.getString("MealType")
                );

                pref.setAllergies(
                        rs.getString("Allergies")
                );

                pref.setActivityLevel(
                        rs.getString("ActivityLevel")
                );

                pref.setAge(
                        rs.getInt("Age")
                );

                pref.setHeight(
                        rs.getDouble("Height")
                );

                pref.setWeight(
                        rs.getDouble("Weight")
                );

                pref.setGender(
                        rs.getString("Gender")
                );
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return pref;
    }

    // UPDATE USER PREFERENCES
    public boolean updatePreferences(RecommendationPreference pref) {

        boolean status = false;

        try {

            conn = DBConnection.getConnection();

             String sql =
                 "UPDATE recommendation_preferences "
               + "SET DietaryGoal=?, "
               + "PreferenceType=?, "
               + "PreferredCuisine=?, "
               + "MealType=?, "
               + "Allergies=?, "
               + "ActivityLevel=?, "
               + "Age=?, "
               + "Height=?, "
               + "Weight=?, "
               + "Gender=? "
               + "WHERE UserID=?";

             ps = conn.prepareStatement(sql);

             ps.setString(1, pref.getDietaryGoal());
             ps.setString(2, pref.getPreferenceType());
             ps.setString(3, pref.getPreferredCuisine());
             ps.setString(4, pref.getMealType());
             ps.setString(5, pref.getAllergies());
             ps.setString(6, pref.getActivityLevel());
             ps.setInt(7, pref.getAge());
             ps.setDouble(8, pref.getHeight());
             ps.setDouble(9, pref.getWeight());
             ps.setString(10, pref.getGender());
             ps.setString(11, pref.getUserID());

            int row = ps.executeUpdate();

            if (row > 0) {
                status = true;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return status;
    }

    // CHECK IF USER ALREADY HAS PREFERENCES
    public boolean preferenceExists(String userID) {

        boolean exists = false;

        try {

            conn = DBConnection.getConnection();

            String sql =
                "SELECT * "
              + "FROM recommendation_preferences "
              + "WHERE UserID=?";

            ps = conn.prepareStatement(sql);

            ps.setString(1, userID);

            rs = ps.executeQuery();

            if (rs.next()) {
                exists = true;
            }

        } catch (SQLException e) {

            e.printStackTrace();
        }

        return exists;
    }
}
