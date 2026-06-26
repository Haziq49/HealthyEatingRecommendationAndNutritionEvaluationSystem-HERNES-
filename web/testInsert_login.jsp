<%@ page import="java.sql.*" %>
<%@ page import="util.DBConnection" %>
<%@ page import="java.io.PrintWriter" %>
<%@ page import="java.io.FileWriter" %>
<%
    StringBuilder sb = new StringBuilder();
    sb.append("Testing Database Inserts\n");
    
    // 1. Test insertIngredient
    sb.append("Testing insertIngredient\n");
    String testName = "TestIngredient_" + System.currentTimeMillis();
    String sql1 = "INSERT INTO ingredient (IngredientName, normalized_name) VALUES (?, ?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql1, Statement.RETURN_GENERATED_KEYS)) {
        ps.setString(1, testName);
        ps.setString(2, testName.toLowerCase());
        int rows = ps.executeUpdate();
        sb.append("Inserted with normalized_name. Rows: " + rows + "\n");
    } catch (Exception e) {
        sb.append("Failed with normalized_name: " + e.getMessage() + "\n");
    }

    String sql2 = "INSERT INTO ingredient (IngredientName) VALUES (?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql2, Statement.RETURN_GENERATED_KEYS)) {
        ps.setString(1, testName + "_no_norm");
        int rows = ps.executeUpdate();
        sb.append("Inserted WITHOUT normalized_name. Rows: " + rows + "\n");
    } catch (Exception e) {
        sb.append("Failed WITHOUT normalized_name: " + e.getMessage() + "\n");
    }
    
    // 2. Test recipeingredient insert
    sb.append("Testing insertRecipeIngredient\n");
    String sql3 = "INSERT INTO recipeingredient (RecipeID, IngredientID, Quantity, Unit) VALUES (?, ?, ?, ?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql3)) {
        ps.setInt(1, 1); // assume recipe 1 exists
        ps.setInt(2, 1); // assume ingredient 1 exists
        ps.setNull(3, java.sql.Types.DECIMAL); // test null quantity
        ps.setString(4, "cup");
        int rows = ps.executeUpdate();
        sb.append("Inserted into recipeingredient with NULL quantity. Rows: " + rows + "\n");
    } catch (Exception e) {
        sb.append("Failed recipeingredient with NULL quantity: " + e.getMessage() + "\n");
    }
    
    try (PrintWriter pw = new PrintWriter(new FileWriter("c:\\Users\\haziq\\OneDrive\\Documents\\NetBeansProjects\\PITA\\web\\test_results.txt"))) {
        pw.print(sb.toString());
    }
%>
