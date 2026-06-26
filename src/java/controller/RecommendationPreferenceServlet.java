package controller;

import dao.RecommendationPreferenceDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.RecommendationPreference;
import model.User;

@WebServlet(name = "RecommendationPreferenceServlet",
            urlPatterns = {"/RecommendationPreferenceServlet"})
public class RecommendationPreferenceServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request,
                                  HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        User user = session == null ? null : (User) session.getAttribute("user");

        // Security check
        if (user == null || user.getUserID() == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Get logged-in UserID from session user
        String userID = user.getUserID();
        String action = request.getParameter("action");

        RecommendationPreferenceDAO dao =
                new RecommendationPreferenceDAO();

        // SAVE PREFERENCES
        if ("savePreferences".equals(action)) {

            RecommendationPreference pref =
                    new RecommendationPreference();

            pref.setUserID(userID);

            pref.setDietaryGoal(
                    request.getParameter("dietaryGoal")
            );

            pref.setPreferenceType(
                    request.getParameter("preferenceType")
            );

            pref.setPreferredCuisine(
                    request.getParameter("preferredCuisine")
            );

            pref.setMealType(
                    request.getParameter("mealType")
            );

            pref.setAllergies(
                    request.getParameter("allergies")
            );

            pref.setActivityLevel(
                    request.getParameter("activityLevel")
            );

            String ageStr = request.getParameter("age");
            int age = 0;
            if (ageStr != null && !ageStr.trim().isEmpty()) {
                try {
                    age = Integer.parseInt(ageStr.trim());
                } catch (NumberFormatException e) {}
            }
            pref.setAge(age);

            String heightStr = request.getParameter("height");
            double height = 0.0;
            if (heightStr != null && !heightStr.trim().isEmpty()) {
                try {
                    height = Double.parseDouble(heightStr.trim());
                } catch (NumberFormatException e) {}
            }
            pref.setHeight(height);

            String weightStr = request.getParameter("weight");
            double weight = 0.0;
            if (weightStr != null && !weightStr.trim().isEmpty()) {
                try {
                    weight = Double.parseDouble(weightStr.trim());
                } catch (NumberFormatException e) {}
            }
            pref.setWeight(weight);

            pref.setGender(request.getParameter("gender"));

            boolean status;
            if (dao.preferenceExists(userID)) {
                status = dao.updatePreferences(pref);
            } else {
                status = dao.savePreferences(pref);
            }

            if (status) {

                response.sendRedirect(
                        "user/profileUser.jsp?success=1"
                );

            } else {

                response.sendRedirect(
                        "user/profileUser.jsp?error=1"
                );
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        processRequest(request, response);
    }
}
