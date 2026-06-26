package model;

public class RecommendationPreference {

    private int preferenceID;
    private String userID;

    private String dietaryGoal;
    private String preferenceType;
    private String preferredCuisine;
    private String mealType;
    private String allergies;
    private String activityLevel;
    
    // New demographics fields for BMR/TDEE calculation
    private int age;
    private double height;
    private double weight;
    private String gender;

    // Default Constructor
    public RecommendationPreference() {
    }

    // GETTER & SETTER

    public int getPreferenceID() {
        return preferenceID;
    }

    public void setPreferenceID(int preferenceID) {
        this.preferenceID = preferenceID;
    }

    public String getUserID() {
        return userID;
    }

    public void setUserID(String userID) {
        this.userID = userID;
    }

    public String getDietaryGoal() {
        return dietaryGoal;
    }

    public void setDietaryGoal(String dietaryGoal) {
        this.dietaryGoal = dietaryGoal;
    }

    public String getPreferenceType() {
        return preferenceType;
    }

    public void setPreferenceType(String preferenceType) {
        this.preferenceType = preferenceType;
    }

    public String getPreferredCuisine() {
        return preferredCuisine;
    }

    public void setPreferredCuisine(String preferredCuisine) {
        this.preferredCuisine = preferredCuisine;
    }

    public String getMealType() {
        return mealType;
    }

    public void setMealType(String mealType) {
        this.mealType = mealType;
    }

    public String getAllergies() {
        return allergies;
    }

    public void setAllergies(String allergies) {
        this.allergies = allergies;
    }

    public String getActivityLevel() {
        return activityLevel;
    }

    public void setActivityLevel(String activityLevel) {
        this.activityLevel = activityLevel;
    }

    public int getAge() {
        return age;
    }

    public void setAge(int age) {
        this.age = age;
    }

    public double getHeight() {
        return height;
    }

    public void setHeight(double height) {
        this.height = height;
    }

    public double getWeight() {
        return weight;
    }

    public void setWeight(double weight) {
        this.weight = weight;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }
}
