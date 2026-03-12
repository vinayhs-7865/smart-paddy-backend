import pandas as pd
import random

records = []

for i in range(5000):

    # soil moisture %
    soil_moisture = random.randint(10, 90)

    # temperature °C
    temperature = random.randint(22, 40)

    # humidity %
    humidity = random.randint(40, 90)

    # crop age days
    crop_age = random.randint(1, 120)

    # rainfall forecast
    rain_expected = random.choice([0, 1])

    # land size acres
    land_size = round(random.uniform(0.5, 5.0), 2)

    # Paddy growth stage logic
    if crop_age <= 20:
        stage = "seedling"
        water_factor = 0.8
    elif crop_age <= 45:
        stage = "tillering"
        water_factor = 1.2
    elif crop_age <= 70:
        stage = "vegetative"
        water_factor = 1.4
    elif crop_age <= 100:
        stage = "reproductive"
        water_factor = 1.3
    else:
        stage = "ripening"
        water_factor = 0.7

    # irrigation decision logic
    if soil_moisture < 30:
        water_required = 1
    elif soil_moisture < 45 and rain_expected == 0:
        water_required = 1
    else:
        water_required = 0

    records.append([
        soil_moisture,
        temperature,
        humidity,
        crop_age,
        rain_expected,
        land_size,
        stage,
        water_required
    ])

columns = [
    "soil_moisture",
    "temperature",
    "humidity",
    "crop_age",
    "rain_expected",
    "land_size",
    "growth_stage",
    "water_required"
]

df = pd.DataFrame(records, columns=columns)

df.to_csv("paddy_irrigation_dataset.csv", index=False)

print("Dataset generated successfully with", len(df), "records")