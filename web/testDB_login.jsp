<%@ page import="java.sql.*" %>
<%@ page import="util.DBConnection" %>
<%@ page import="dao.RecipeDAO" %>
<%
    out.println("<h3>Testing Database Inserts</h3>");
    RecipeDAO dao = new RecipeDAO();
    
    // 1. Test insertIngredient
    out.println("<h4>Testing insertIngredient</h4>");
    String testName = "TestIngredient_" + System.currentTimeMillis();
    String sql1 = "INSERT INTO ingredient (IngredientName, normalized_name) VALUES (?, ?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql1, Statement.RETURN_GENERATED_KEYS)) {
        ps.setString(1, testName);
        ps.setString(2, testName.toLowerCase());
        int rows = ps.executeUpdate();
        out.println("Inserted with normalized_name. Rows: " + rows + "<br>");
    } catch (Exception e) {
        out.println("Failed with normalized_name: " + e.getMessage() + "<br>");
    }

    String sql2 = "INSERT INTO ingredient (IngredientName) VALUES (?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql2, Statement.RETURN_GENERATED_KEYS)) {
        ps.setString(1, testName + "_no_norm");
        int rows = ps.executeUpdate();
        out.println("Inserted WITHOUT normalized_name. Rows: " + rows + "<br>");
    } catch (Exception e) {
        out.println("Failed WITHOUT normalized_name: " + e.getMessage() + "<br>");
    }
    
    // 2. Test recipeingredient insert
    out.println("<h4>Testing insertRecipeIngredient</h4>");
    String sql3 = "INSERT INTO recipeingredient (RecipeID, IngredientID, Quantity, Unit) VALUES (?, ?, ?, ?)";
    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql3)) {
        ps.setInt(1, 1); // assume recipe 1 exists
        ps.setInt(2, 1); // assume ingredient 1 exists
        ps.setNull(3, java.sql.Types.DECIMAL); // test null quantity
        ps.setString(4, "cup");
        int rows = ps.executeUpdate();
        out.println("Inserted into recipeingredient with NULL quantity. Rows: " + rows + "<br>");
    } catch (Exception e) {
        out.println("Failed recipeingredient with NULL quantity: " + e.getMessage() + "<br>");
    }
    
%>
