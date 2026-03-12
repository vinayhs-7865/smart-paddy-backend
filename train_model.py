import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
import joblib

data = pd.read_csv("paddy_irrigation_dataset.csv")

# Convert growth stage text → numeric
stage_map = {
    "seedling": 0,
    "tillering": 1,
    "vegetative": 2,
    "reproductive": 3,
    "ripening": 4
}

data["growth_stage"] = data["growth_stage"].map(stage_map)

# Features
X = data.drop("water_required", axis=1)

# Target
y = data["water_required"]

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42
)

model = RandomForestClassifier(n_estimators=200)

model.fit(X_train, y_train)

accuracy = model.score(X_test, y_test)

print("Model Accuracy:", accuracy)

joblib.dump(model, "irrigation_model.pkl")

print("Model saved successfully")