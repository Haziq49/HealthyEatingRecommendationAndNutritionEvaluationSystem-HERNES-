<%@page import="java.sql.*, util.DBConnection"%>
<%
    Connection conn = null;
    PreparedStatement ps = null;
    int rows = 0;
    try {
        conn = DBConnection.getConnection();
        String sql = "UPDATE recipe SET " +
            "DietaryGoal = ELT(FLOOR(1 + RAND() * 4), 'Weight Loss', 'Muscle Gain', 'Healthy Eating', 'Maintain Weight'), " +
            "PreferredCuisine = ELT(FLOOR(1 + RAND() * 6), 'Malaysian', 'Western', 'Chinese', 'Korean', 'Japanese', 'Indian'), " +
            "MealType = ELT(FLOOR(1 + RAND() * 3), 'Breakfast', 'Lunch', 'Dinner'), " +
            "PreferenceType = ELT(FLOOR(1 + RAND() * 6), 'Vegetarian', 'Vegan', 'High Protein', 'Low Sugar', 'Low Fat', 'Halal')";
        ps = conn.prepareStatement(sql);
        rows = ps.executeUpdate();
        out.print("SUCCESS: Updated " + rows + " recipes.");
    } catch (Exception e) {
        out.print("ERROR: " + e.getMessage());
    } finally {
        if (ps != null) ps.close();
        if (conn != null) conn.close();
    }
%>
