library(WDI)
library(dplyr)
library(readr)

# 1. Stiahnutie 1. datasetu: Emisie CO2 na obyvateľa (metrické tony) - Svet (2000 - 2022)
df_co2 <- WDI(
  country = "all",
  indicator = c(co2_pc = "EN.GHG.CO2.PC.CE.AR5"),
  start = 2000, end = 2022, extra = TRUE
)

# 2. Stiahnutie 2. datasetu: HDP na obyvateľa v parite kúpnej sily (stále ceny USD)
df_hdp <- WDI(
  country = "all",
  indicator = c(hdp_pc = "NY.GDP.PCAP.PP.KD"),
  start = 2000, end = 2022
)

# 3. Stiahnutie 3. datasetu: Podiel obnoviteľných zdrojov energie (%)
df_oze <- WDI(
  country = "all",
  indicator = c(oze_podiel = "EG.FEC.RNEW.ZS"),
  start = 2000, end = 2022
)

# 4. Stiahnutie 4. datasetu: Spotreba energie na obyvateľa (kg ropného ekvivalentu)
df_energia <- WDI(
  country = "all",
  indicator = c(energia_pc = "EG.USE.PCAP.KG.OE"),
  start = 2000, end = 2022
)

# Vytvorenie priečinka data a uloženie surových snímok pred spojením
if (!dir.exists("data")) dir.create("data")
snimka_datum <- Sys.Date()

saveRDS(df_co2 %>% mutate(datum_stiahnutia = snimka_datum), file.path("data", "raw_co2.rds"))
saveRDS(df_hdp %>% mutate(datum_stiahnutia = snimka_datum), file.path("data", "raw_hdp.rds"))
saveRDS(df_oze %>% mutate(datum_stiahnutia = snimka_datum), file.path("data", "raw_oze.rds"))
saveRDS(df_energia %>% mutate(datum_stiahnutia = snimka_datum), file.path("data", "raw_energia.rds"))

# Spojenie datasetov cez kľúč (kód krajiny iso2c + rok year) a pridanie dátumu stiahnutia
spojene_data <- df_co2 %>%
  select(iso2c, iso3c, country, region, income, year, co2_pc) %>%
  inner_join(df_hdp %>% select(iso2c, year, hdp_pc), by = c("iso2c", "year")) %>%
  inner_join(df_oze %>% select(iso2c, year, oze_podiel), by = c("iso2c", "year")) %>%
  inner_join(df_energia %>% select(iso2c, year, energia_pc), by = c("iso2c", "year")) %>%
  mutate(datum_stiahnutia = snimka_datum)

write_csv(spojene_data, file.path("data", "worldbank_snimka_CO2.csv"))
saveRDS(spojene_data, file.path("data", "worldbank_snimka_CO2.rds"))
cat("Hotovo! Uložených riadkov:", nrow(spojene_data), "| Dátum stiahnutia:", as.character(snimka_datum), "\n")
