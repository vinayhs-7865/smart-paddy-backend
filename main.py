import os
from fastapi import FastAPI
import requests
import firebase_admin
from firebase_admin import credentials, db
import joblib
from datetime import date

app = FastAPI()

cred = credentials.Certificate(os.getenv("FIREBASE_KEY_PATH"))

firebase_admin.initialize_app(cred, {
    "databaseURL": "https://smart-paddy-watering-default-rtdb.asia-southeast1.firebasedatabase.app/"
})

model = joblib.load("irrigation_model.pkl")

OPENWEATHER_API_KEY = os.getenv("OPENWEATHER_API_KEY")


@app.get("/predict")
def predict_irrigation(lat: float, lon: float, land_size: float, planting_date: str):

    try:

        planting = date.fromisoformat(planting_date)
        today = date.today()
        crop_age = (today - planting).days

        if crop_age <= 20:
            growth_stage = 0
        elif crop_age <= 45:
            growth_stage = 1
        elif crop_age <= 70:
            growth_stage = 2
        elif crop_age <= 100:
            growth_stage = 3
        else:
            growth_stage = 4

        ref = db.reference("SmartPaddy")
        data = ref.get()

        temperature = data.get("temperature")
        humidity = data.get("humidity")
        soil = data.get("soil")

        url = f"https://api.openweathermap.org/data/2.5/forecast?lat={lat}&lon={lon}&appid={OPENWEATHER_API_KEY}&units=metric"

        weather_data = requests.get(url).json()

        rain_day = None

        for item in weather_data["list"]:

            weather = item["weather"][0]["main"]

            if weather == "Rain":

                timestamp = item["dt"]
                days = int((timestamp - weather_data["list"][0]["dt"]) / 86400)

                rain_day = days
                break

        rain_expected = 1 if rain_day is not None else 0

        features = [[soil, temperature, humidity, crop_age, rain_expected, land_size, growth_stage]]

        prediction = model.predict(features)

        water_required = bool(prediction[0])

        liters = 0
        recommendation = "No irrigation needed"

        if water_required:

            if rain_day is None:
                liters = int(4000 * land_size)
                recommendation = "No rain expected within 5 days. Irrigate fully."

            elif rain_day <= 2:
                liters = 0
                recommendation = "Rain expected within 1–2 days. No irrigation needed."

            elif rain_day == 3:
                liters = int(1000 * land_size)
                recommendation = "Rain expected in 3 days. Minimal irrigation recommended."

            elif rain_day == 4:
                liters = int(2000 * land_size)
                recommendation = "Rain expected in 4 days. Light irrigation recommended."

            elif rain_day == 5:
                liters = int(3000 * land_size)
                recommendation = "Rain expected in 5 days. Moderate irrigation recommended."

        return {
            "crop_age_days": crop_age,
            "temperature": temperature,
            "humidity": humidity,
            "soil_moisture": soil,
            "rain_expected": rain_expected,
            "rain_in_days": rain_day,
            "water_required": water_required,
            "liters_required": liters,
            "recommendation": recommendation
        }

    except Exception as e:
        return {"error": str(e)}