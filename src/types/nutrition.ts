export type ThemeMode = 'system' | 'light' | 'dark';

export type BuiltInAccentId = 'cobalt' | 'teal' | 'sage' | 'indigo';
export type AccentId = 'system' | BuiltInAccentId;

export type MealType = 'breakfast' | 'lunch' | 'dinner' | 'snack';

export type FoodCategory =
  | 'south-indian'
  | 'fast-food'
  | 'drinks'
  | 'staples'
  | 'custom';

export interface FoodItem {
  id: string;
  name: string;
  brand?: string;
  category: Exclude<FoodCategory, 'custom'>;
  servingLabel: string;
  calories: number;
  protein: number; // grams
  carbs: number;   // grams
  fat: number;     // grams
  tags?: string[];
}

export interface FoodEntry {
  id: string;
  date: string; // YYYY-MM-DD
  foodId: string;
  name: string;
  brand?: string;
  category: FoodCategory;
  mealType: MealType;
  servingLabel: string;
  servings: number;
  /** Per-serving values so serving multipliers stay exact */
  caloriesPerServing: number;
  proteinPerServing: number;
  carbsPerServing: number;
  fatPerServing: number;
  createdAt: string; // ISO timestamp
}

export type BiologicalSex = 'male' | 'female';
export type ActivityLevel = 'sedentary' | 'light' | 'moderate' | 'active';
export type FitnessGoal = 'lose' | 'maintain' | 'gain';

export interface UserGoals {
  calorieGoal: number; // kcal per day
  proteinGoal: number; // grams per day
  carbsGoal: number;   // grams per day
  fatGoal: number;     // grams per day
}

export interface UserProfile {
  age: number;
  sex: BiologicalSex;
  heightCm: number;
  weightKg: number;
  activityLevel: ActivityLevel;
  fitnessGoal: FitnessGoal;
}

export interface AppState {
  themeMode: ThemeMode;
  accentId: AccentId;
  goals: UserGoals;
  profile: UserProfile;
  entries: FoodEntry[];
  customFoods: FoodItem[];
  seeded: boolean;
  demoMode: boolean;
  hasLoggedFirstMeal: boolean;
}
