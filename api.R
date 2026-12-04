library(tidyverse)
library(tidymodels)
library(plumber)

# Read and preprocess the data
melb_data <- read_csv("melb_data.csv")

housing <- melb_data |>
  select(Price, Rooms, Type, Distance) |>
  mutate(Type = as.factor(Type)) |>
  drop_na()

# Create the recipe
housing_rec <- recipe(Price ~ Rooms + Type + Distance,
                      data = housing)

# Define the selected model
rf_mod <- rand_forest(mtry = 3) |>
  set_engine("ranger") |>
  set_mode("regression")

# Create the workflow
rf_wf <- workflow() |>
  add_recipe(housing_rec) |>
  add_model(rf_mod)

# Fit the model to the entire dataset
set.seed(123)

housing_final_fit <- rf_wf |>
  fit(housing)

#* Predict property price
#* @param Rooms Number of rooms
#* @param Type Property type (h, t, or u)
#* @param Distance Distance from the city center
#* @get /pred
function(Rooms = mean(housing$Rooms),
         Type = "h",
         Distance = mean(housing$Distance)) {
  
  new_data <- tibble(
    Rooms = as.numeric(Rooms),
    Type = factor(Type, levels = levels(housing$Type)),
    Distance = as.numeric(Distance)
  )
  
  predict(housing_final_fit, new_data = new_data)
}
# Example API calls:
# http://localhost:8000/pred
# http://localhost:8000/pred?Rooms=3&Type=h&Distance=5
# http://localhost:8000/pred?Rooms=2&Type=u&Distance=10

#* Provide project information
#* @get /info
function() {
  list(
    name = "Grace Haley",
    url = "https://gracehaley2.github.io/ST558-Final-Project/"
  )
}