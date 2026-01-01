# TAM LAYİHƏ - İSTİFADƏ TƏLİMATI

## LAYİHƏNİN MƏQSƏDI

Azərbaycan Respublikası üçün beynəlxalq standartlara uyğun təhsil materialları yaratmaq:
- **Standartlar**: Təhsil standartları (8 ölkənin təcrübəsi əsasında)
- **Kurrikulumlar**: Tədris planları
- **Dərsliklər**: Dərs vəsaitləri

## SİSTEM ARXİTEKTURASI
```
Tam_laihe_SI/
├── 01_Bazalar/          # PostgreSQL strukturu və skriptlər
├── 02_Standartlar/      # Yaradılmış standartlar
├── 03_Kurrikulumlar/    # Yaradılmış kurrikulumlar
├── 04_Derslikler/       # Yaradılmış dərsliklər
├── 05_Scripts/          # R skriptləri
├── 06_Neticeler/        # Final çıxışlar
└── 07_Dokumentler/      # Sənədlər və təlimatlar
```

## ƏSAS KOMPONENTLƏR

### 1. Database (PostgreSQL)
- **Baza adı**: `arti_education_full`
- **Əsas cədvəllər**: countries, subjects, grades, standards, curricula, textbooks
- **Status**: ✅ Qurulub və işləyir

### 2. R Skriptləri

| Skript | Məqsəd |
|--------|--------|
| 00_database_connection.R | Baza əlaqəsi |
| 01_import_standards.R | Standartları import etmək |
| 02_import_curricula.R | Kurrikulumları import etmək |
| 03_import_textbooks.R | Dərslikləri import etmək |
| 04_ai_functions.R | Claude API funksiyaları |
| 05_generate_standards.R | AI ilə standart yaratmaq |
| 06_manual_add_standard.R | Manual standart əlavə etmək |
| status_check.R | Sistem statusunu yoxlamaq |
| master_workflow.R | Əsas iş axını |

### 3. AI İnteqrasiyası
- **Model**: Claude Sonnet 4 (claude-sonnet-4-20250514)
- **API Key**: `.env` faylında saxlanılır
- **İstifadə**: Nümunəvi materiallar yaratmaq

## ƏSAS İŞ AXINI

### ADDIM 1: Standartları Toplamaq
```bash
# 7 ölkənin standartlarını əlavə et
Rscript 05_Scripts/06_manual_add_standard.R
```

### ADDIM 2: Nümunəvi Standart Yaratmaq
```bash
# AI ilə Azərbaycan standartı yarat
Rscript 05_Scripts/05_generate_standards.R
```

### ADDIM 3: Kurrikulum Yaratmaq
```bash
# Standart əsasında kurrikulum yarat
# (Skript hazırlanır)
```

### ADDIM 4: Dərslik Yaratmaq
```bash
# Standart və kurrikulum əsasında dərslik yarat
# (Skript hazırlanır)
```

## MASTER SKRİPT

Bütün prosesi interaktiv idarə etmək üçün:
```bash
cd ~/Desktop/Tam_laihe_SI
./RUN_FULL_PROCESS.sh
```

## TƏKLİFLƏR

### İlk İstifadə
1. Status yoxlayın: `Rscript 05_Scripts/status_check.R`
2. Test edin: 1-ci sinif Riyaziyyat üçün standart yaradın
3. Nəticəni yoxlayın: `02_Standartlar/` qovluğunda
4. Bazada yoxlayın: PostgreSQL sorğuları ilə

### Genişləndirmə
- 2-4-cü siniflər üçün təkrarlayın
- Digər fənlər əlavə edin (Fizika, Kimya və s.)
- Kurrikulum və dərslik yaratma skriptlərini tamamlayın

## TEXNIKI TƏLİMAT

### Tələblər
- PostgreSQL 14+
- R 4.0+
- R paketləri: DBI, RPostgres, tidyverse, httr, jsonlite
- Claude API key

### Quraşdırma
```bash
# PostgreSQL başlat
brew services start postgresql

# R paketlərini yüklə
Rscript -e "install.packages(c('DBI', 'RPostgres', 'tidyverse', 'httr', 'jsonlite'))"

# API key konfiqurasiya et
echo "ANTHROPIC_API_KEY=your-key-here" > .env
```

## ƏLAQƏ VƏ DƏSTƏK

**Layihə**: ARTI - Assessment, Analysis and Monitoring  
**Müəllif**: Tariyel Talıbov  
**Tarix**: 2025-01-01

---

*Bu layihə Azərbaycan təhsil sisteminin inkişafı üçün yaradılmışdır.*
