package dao;

import util.DBConnection;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;

public class TestDB {
    public static void main(String[] args) {
        try (Connection conn = DBConnection.getConnection()) {
            DatabaseMetaData metaData = conn.getMetaData();
            
            System.out.println("--- ingredient table ---");
            ResultSet rs1 = metaData.getColumns(null, null, "ingredient", null);
            while (rs1.next()) {
                System.out.println(rs1.getString("COLUMN_NAME") + " - " + rs1.getString("TYPE_NAME") + " - NULLABLE: " + rs1.getInt("NULLABLE"));
            }
            
            System.out.println("--- recipeingredient table ---");
            ResultSet rs2 = metaData.getColumns(null, null, "recipeingredient", null);
            while (rs2.next()) {
                System.out.println(rs2.getString("COLUMN_NAME") + " - " + rs2.getString("TYPE_NAME") + " - NULLABLE: " + rs2.getInt("NULLABLE"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
