/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

import java.io.Serializable;
import java.sql.Timestamp;

public class RecipeNutrient implements Serializable {

    private int recipeNutrientId;
    private int recipeId;
    private int subNutrientID;
    private String nutrientName;
    private String subNutrientName;
    private String unit;
    private double nutrientValue;
    private String enteredBy;
    private Timestamp updatedAt;

    // =========================
    // DEFAULT CONSTRUCTOR
    // =========================
    public RecipeNutrient() {
    }

    // =========================
    // CONSTRUCTOR
    // =========================
    public RecipeNutrient(
            int recipeId,
            int subNutrientID,
            double nutrientValue,
            String enteredBy) {

        this.recipeId = recipeId;
        this.subNutrientID = subNutrientID;
        this.nutrientValue = nutrientValue;
        this.enteredBy = enteredBy;
    }

    // =========================
    // GETTERS & SETTERS
    // =========================
    public int getRecipeNutrientId() {
        return recipeNutrientId;
    }

    public void setRecipeNutrientId(int recipeNutrientId) {
        this.recipeNutrientId = recipeNutrientId;
    }

    public int getRecipeId() {
        return recipeId;
    }

    public void setRecipeId(int recipeId) {
        this.recipeId = recipeId;
    }

    public int getSubNutrientID() {
        return subNutrientID;
    }

    public void setSubNutrientID(int subNutrientID) {
        this.subNutrientID = subNutrientID;
    }

    public String getNutrientName() {
        return nutrientName;
    }

    public void setNutrientName(String nutrientName) {
        this.nutrientName = nutrientName;
    }

    public String getUnit() {
        return unit;
    }

    public void setUnit(String unit) {
        this.unit = unit;
    }

    public String getSubNutrientName() {
        return subNutrientName;
    }

    public void setSubNutrientName(String subNutrientName) {
        this.subNutrientName = subNutrientName;
    }

    public double getNutrientValue() {
        return nutrientValue;
    }

    public void setNutrientValue(double nutrientValue) {
        this.nutrientValue = nutrientValue;
    }

    public String getEnteredBy() {
        return enteredBy;
    }

    public void setEnteredBy(String enteredBy) {
        this.enteredBy = enteredBy;
    }

    public Timestamp getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Timestamp updatedAt) {
        this.updatedAt = updatedAt;
    }
}
