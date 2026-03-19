#This script adds house district and senate district data to each MHC location data.
#Then, it adds back the existing coordinate data

library(sf)
library(dplyr)
library(lwgeom)

lara_df <- read_csv("Michigan_MHCs_2025_with_lara_coords.csv")
lara_df$County <- str_to_title(lara_df$County)

lara_df

house_districts <- st_read("Michigan_State_House_Districts_2021.json")  # Map Layer (Geographic Boundaries) - it changes every 10 years so don't have to change
senate_districts <- st_read("Michigan_State_Senate_Districts_2021.json")

lara_sf <- st_as_sf(lara_df,
                  coords = c("longitude", "latitude"),
                  crs = 4326)

house_districts <- st_transform(house_districts, st_crs(lara_sf))
senate_districts <- st_transform(senate_districts, st_crs(lara_sf))

lara_with_districts <- st_join(lara_sf, house_districts, join = st_intersects)

lara_with_house <- lara_with_districts %>%
  mutate(`House district` = NAME)

lara_with_house <- lara_with_house %>%
  select(-geometry,-ShapeSTLength,-ShapeSTArea,-PENINSULA,-LAYOUT,-VER,-ACRES,
         -SQMILES,-SQKM,-URL,-PARTY,-LEGISLATOR,-TYPE,-LABEL,-NAME,-OBJECTID)

lara_with_house_senate <- st_join(lara_with_house, senate_districts, join = st_intersects)

lara_with_house_senate <- lara_with_house_senate %>%
  mutate(`Senate district` = NAME)

lara_with_house_senate <- lara_with_house_senate %>%
  select(-geometry,-ShapeSTLength,-ShapeSTArea,-PENINSULA,-LAYOUT,-VER,-ACRES,
         -SQMILES,-SQKM,-URL,-PARTY,-LEGISLATOR,-TYPE,-LABEL,-NAME,-OBJECTID)
lara_with_house_senate <- lara_with_house_senate %>%
  st_drop_geometry()

lara_final <- bind_cols(lara_with_house_senate, lara_df %>% select(latitude, longitude))

write.csv(lara_final, "lara_house-senate_districts_coords.csv")
