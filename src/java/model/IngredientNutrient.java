/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

/**
 *
 * @author haziq
 */
public class IngredientNutrient {

    private int ingredientNutrientID;
    private int ingredientID;
    private int subNutrientID;
    private String subNutrientName;

    public int getIngredientNutrientID() {
        return ingredientNutrientID;
    }

    public void setIngredientNutrientID(int ingredientNutrientID) {
        this.ingredientNutrientID = ingredientNutrientID;
    }

    public int getIngredientID() {
        return ingredientID;
    }

    public void setIngredientID(int ingredientID) {
        this.ingredientID = ingredientID;
    }

    public int getSubNutrientID() {
        return subNutrientID;
    }

    public void setSubNutrientID(int subNutrientID) {
        this.subNutrientID = subNutrientID;
    }

    public String getSubNutrientName() {
        return subNutrientName;
    }

    public void setSubNutrientName(String subNutrientName) {
        this.subNutrientName = subNutrientName;
    }

    public String getUnit() {
        return unit;
    }

    public void setUnit(String unit) {
        this.unit = unit;
    }

    public double getValuePer100g() {
        return valuePer100g;
    }

    public void setValuePer100g(double valuePer100g) {
        this.valuePer100g = valuePer100g;
    }
    private String unit;
    private double valuePer100g;
}
