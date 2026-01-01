# ARTI - Assessment, Analysis and Monitoring System

## Layihə Strukturu
```
Tam_laihe_SI/
├── .env                          # API keys (GİZLİ)
├── app.R                         # Shiny Dashboard
├── README.md                     # Bu fayl
├── 01_Referans_Standartlar/      # 7 ölkənin standartları
├── 02_Standartlar/               # AI yaradılmış standartlar
├── 03_Kurrikulumlar/             # AI yaradılmış kurrikulumlar
├── 04_Derslikler/                # AI yaradılmış dərsliklər
├── 05_Scripts/                   # R skriptləri
│   ├── 00_database_connection.R
│   ├── 04_ai_functions.R
│   ├── 05_generate_standards_*.R
│   └── 07_generate_curricula_*.R
├── 06_Logs/                      # Sistem logları
└── 07_Backup/                    # Yedəklər
```

## Texnologiyalar

- **Backend:** R + Shiny
- **Database:** PostgreSQL (arti_education_full)
- **AI:** Claude Sonnet 4.5 (claude-sonnet-4-20250514)
- **Framework:** OECD 2030, UNESCO, PISA, TIMSS, UDL, Bloom, DOK

## İstifadə

### Shiny App işə salmaq:
```r
# RStudio-da:
# app.R açın və "Run App" düyməsi

# Və ya terminaldan:
cd ~/Desktop/Tam_laihe_SI
Rscript -e "shiny::runApp('app.R', port=3838, launch.browser=TRUE)"
```

### Skriptlər:
```bash
# Standart yaratmaq:
cd ~/Desktop/Tam_laihe_SI/05_Scripts
Rscript 05_generate_standards_advanced_verbose.R

# Kurrikulum yaratmaq (modular):
Rscript 07_generate_curricula_modular_fixed.R
```

## Əsas Fayllar

- `app.R` - Professional Shiny dashboard
- `.env` - API keys (PAYLAŞMAYIN!)
- `05_Scripts/00_database_connection.R` - PostgreSQL əlaqə
- `05_Scripts/04_ai_functions.R` - Claude API funksiyalar

## Qeydlər

- Claude API rate limit: 50 sorğu/saat
- Standart ölçüsü: 30-50 KB
- Kurrikulum ölçüsü: 40-60 KB (4 komponent)
- Referans ölkələr: FI, SG, EE, JP, CA, KR, GB

## Müəllif

Azerbaijan Republic Education Institute (ARTI)
2025
