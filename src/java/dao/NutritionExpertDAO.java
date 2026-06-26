/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class NutritionExpertDAO {

    // =========================
    // PENDING RECIPES
    // =========================
    public int getPendingRecipesCount() {

        int total = 0;

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT COUNT(*) FROM recipe "
                    + "WHERE verificationStatus='Pending'";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                total = rs.getInt(1);
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return total;
    }

    // =========================
    // VERIFIED RECIPES
    // =========================
    public int getVerifiedRecipesCount() {

        int total = 0;

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT COUNT(*) FROM recipe "
                    + "WHERE verificationStatus='Verified'";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                total = rs.getInt(1);
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return total;
    }

    // =========================
    // TOTAL NUTRIENTS
    // =========================
    public int getTotalNutrients() {

        int total = 0;

        try {

            Connection conn
                    = DBConnection.getConnection();

            String sql
                    = "SELECT COUNT(*) FROM recipe";

            PreparedStatement ps
                    = conn.prepareStatement(sql);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                total = rs.getInt(1);
            }

            conn.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        return total;
    }
}
