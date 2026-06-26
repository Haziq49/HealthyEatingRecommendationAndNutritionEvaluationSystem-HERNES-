/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package model;

/**
 *
 * @author haziq
 */

public class IngredientItem {
    private String IngredientName;
    private String Quantity;
    private String Unit;

    public String getIngredientName() { return IngredientName; }
    public void setIngredientName(String ingredientName) { this.IngredientName = ingredientName; }

    public String getQuantity() { return Quantity; }
    public void setQuantity(String quantity) { this.Quantity = quantity; }

    public String getUnit() { return Unit; }
    public void setUnit(String unit) { this.Unit = unit; }
    
    private int ingredientID;
    public int getIngredientID() { return ingredientID; }
    public void setIngredientID(int ingredientID) { this.ingredientID = ingredientID; }
    
    private Double caloriesPer100g;
    public Double getCaloriesPer100g() { return caloriesPer100g; }
    public void setCaloriesPer100g(Double caloriesPer100g) { this.caloriesPer100g = caloriesPer100g; }

}

