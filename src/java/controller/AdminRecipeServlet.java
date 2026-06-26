package controller;

import dao.RecipeDAO;
import dao.RecipeVerificationDAO;
import model.User;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminRecipeServlet")
public class AdminRecipeServlet extends HttpServlet {

    private RecipeDAO recipeDAO;
    private RecipeVerificationDAO verificationDAO;

    @Override
    public void init() throws ServletException {
        recipeDAO = new RecipeDAO();
        verificationDAO = new RecipeVerificationDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        User loggedInUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (loggedInUser == null || !"admin".equalsIgnoreCase(loggedInUser.getRole())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");
        String recipeIDParam = request.getParameter("recipeID");

        if (action == null || recipeIDParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/manageRecipes.jsp");
            return;
        }

        int recipeID;
        try {
            recipeID = Integer.parseInt(recipeIDParam);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/manageRecipes.jsp");
            return;
        }

        if ("Approve".equals(action)) {
            verificationDAO.updateRecipeStatus(recipeID, "Verified");
        } else if ("Reject".equals(action)) {
            verificationDAO.updateRecipeStatus(recipeID, "Rejected");
        } else if ("Delete".equals(action)) {
            recipeDAO.deleteRecipe(recipeID);
        }

        response.sendRedirect(request.getContextPath() + "/admin/manageRecipes.jsp");
    }
}
