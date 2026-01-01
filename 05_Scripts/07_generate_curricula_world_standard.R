# =====================================================
# Dünya Standartlarına Uyğun Kurrikulum Yaratma
# 4 Əsas Komponent + Beynəlxalq Çərçivələr
# =====================================================

cat("\n")
cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   DÜNYA STANDARTLARI İLƏ KURRİKULUM YARATMA               ║\n")
cat("║   4 Əsas Komponent                                        ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

suppressPackageStartupMessages({
  library(DBI)
  library(RPostgres)
  library(tidyverse)
  library(httr)
  library(jsonlite)
})

source("00_database_connection.R")
source("04_ai_functions.R")

cat("✅ Hazırlıq tamamlandı\n\n")

con <- connect_db()
if (is.null(con)) stop("❌ Baza əlaqəsi qurulmadı!")

# Ölkə seçimi
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("REFERANS ÖLKƏLƏR (ORİENTİR MƏQSƏDI İLƏ)\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

available <- dbGetQuery(con, "
  SELECT c.code, c.name_az, c.specialty
  FROM curricula cr
  JOIN countries c ON cr.country_id = c.id
  JOIN subjects s ON cr.subject_id = s.id
  JOIN grades g ON cr.grade_id = g.id
  WHERE s.code = 'MATH' AND g.grade_number = 1
  ORDER BY c.code
")

if (nrow(available) > 0) {
  for (i in 1:nrow(available)) {
    cat(sprintf("%d. %-3s - %-20s (%s)\n", i, available$code[i], available$name_az[i], available$specialty[i]))
  }
  
  cat("\nHansı ölkələri orientir kimi istifadə edək?\n")
  cat("0=Heç biri, 1,2,3=Seçim, ALL=Hamısı: ")
  
  selection <- readline()
  
  if (toupper(trimws(selection)) == "ALL") {
    selected_countries <- available$code
  } else if (trimws(selection) == "0") {
    selected_countries <- c()
  } else {
    indices <- as.numeric(strsplit(trimws(selection), ",")[[1]])
    selected_countries <- available$code[indices]
  }
  
  cat("\n✅ Seçildi:", ifelse(length(selected_countries)==0, "Heç biri", paste(selected_countries, collapse=", ")), "\n\n")
} else {
  selected_countries <- c()
  cat("ℹ️  Mövcud kurrikulum yoxdur\n\n")
}

# Azərbaycan standartını oxu
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("AZƏRBAYCAN STANDARTI\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

az_standard <- dbGetQuery(con, "
  SELECT st.standard_text
  FROM standards st
  JOIN countries c ON st.country_id = c.id
  JOIN subjects s ON st.subject_id = s.id  
  JOIN grades g ON st.grade_id = g.id
  WHERE c.code = 'AZ' AND s.code = 'MATH' AND g.grade_number = 1
  AND st.is_ai_generated = TRUE
  ORDER BY st.created_at DESC LIMIT 1
")

if (nrow(az_standard) == 0) stop("❌ Azərbaycan standartı tapılmadı!")

cat("✅ Standart oxundu:", nchar(az_standard$standard_text[1]), "simvol\n\n")

# Referans kurrikulumları topla (qısaldılmış - yalnız əsas struktur)
reference_summary <- ""

if (length(selected_countries) > 0) {
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
  cat("REFERANS ÖLKƏLƏRİN KURRİKULUMLARI (orientir)\n")
  cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")
  
  for (code in selected_countries) {
    cur <- dbGetQuery(con, "
      SELECT cr.curriculum_text, c.name_az
      FROM curricula cr
      JOIN countries c ON cr.country_id = c.id
      WHERE c.code = $1
    ", params = list(code))
    
    if (nrow(cur) > 0) {
      # Sadəcə ilk 1500 simvol - struktur və yanaşma görmək üçün
      reference_summary <- paste0(reference_summary, "\n### ", cur$name_az, "\n")
      reference_summary <- paste0(reference_summary, substr(cur$curriculum_text, 1, 1500), "\n[...]\n\n")
      cat("  ✓", code, "\n")
    }
  }
  cat("\n")
}

# ƏSAS PROMPT - 4 Komponent + Beynəlxalq Çərçivələr
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("AI PROMPT HAZIRLANIР\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

claude_prompt <- sprintf('
# TAPŞİRIQ: BEYNƏLXALQ STANDARTLARDA TƏDRİS KURRİKULUMU

## KONTEKST

Azərbaycan Respublikası üçün **1-ci sinif Riyaziyyat** kurrikulumu hazırla.

**ƏSAS PRİNSİP:** Dünya təhsil liderləri (Finlandiya, Sinqapur, Estoniya, Yaponiya, 
Kanada, Cənubi Koreya, Böyük Britaniya) kimi **4 ƏSAS KOMPONENT** strukturunda.

## AZƏRBAYCAN STANDARTI (Əsas Sənəd)

%s

## BEYNƏLXALQ TƏHSİL ÇƏRÇİVƏLƏRİ

### OECD Learning Framework 2030
- **Transformative Competencies**: Yeni dəyər yaratmaq, Gərginlikləri həll etmək, Məsuliyyət
- **Student Agency**: Şagird özü öyrənmə prosesinin mərkəzində

### UNESCO 4 Pillars of Learning
1. **Learning to Know** - Bilməyi öyrənmək (tənqidi düşüncə)
2. **Learning to Do** - Etməyi öyrənmək (praktik bacarıqlar)
3. **Learning to Be** - Olmağı öyrənmək (şəxsiyyət)
4. **Learning to Live Together** - Birlikdə yaşamağı öyrənmək (əməkdaşlıq)

### 21st Century Skills (P21)
- **4Cs**: Critical Thinking, Communication, Collaboration, Creativity
- **Digital Literacy**: Texnologiya və AI savadlılığı
- **Global Competence**: Qlobal məsələlərə həssaslıq

### PISA/TIMSS Qiymətləndirmə Çərçivəsi
- **Knowing** (Bilmək): Faktlar, konseptlər, prosedurlar
- **Applying** (Tətbiq etmək): Problemləri həll etmə
- **Reasoning** (Məntiqi əsaslandırma): Təhlil, sintez, qiymətləndirmə

### Universal Design for Learning (UDL)
- **Multiple Means of Representation**: Müxtəlif təqdimat üsulları
- **Multiple Means of Action**: Müxtəlif ifadə yolları  
- **Multiple Means of Engagement**: Müxtəlif motivasiya strategiyaları

### Bloom Taxonomy + Webb DOK
- Bloom: Remember → Understand → Apply → Analyze → Evaluate → Create
- DOK: Level 1 (Recall) → Level 2 (Skills) → Level 3 (Strategic) → Level 4 (Extended)

### Süni İntelligent Təhsildə (AI4K12)
- **Personalized Learning**: Adaptiv platformalar
- **Intelligent Tutoring**: Virtual köməkçilər
- **Automated Assessment**: Real-vaxt qiymətləndirmə
- **AI Ethics**: AI-nin etik istifadəsi

%s

## DÖRD ƏSAS KOMPONENT

### KOMPONENT 1: KURRİKULUMUN ÜMUMİ TƏSVİRİ

**Məqsəd və Vizyiya**
- Fənnin əhəmiyyəti və real həyatla əlaqəsi
- İl sonu gözləntiləri (What students will know, understand, and be able to do)
- 21-ci əsr bacarıqları ilə əlaqə
- Əsas kompetensiyalar

**Məlumat**
- Fənn adı, Sinif səviyyəsi
- Həftəlik və illik saat yükü
- İllik struktur (4-5 böyük vahid)

**İllik Məzmun Xəritəsi**
| Vahid | Mövzu | Həftə | Saat | Əsas Konseptlər | Əsas Suallar |
|-------|-------|-------|------|-----------------|--------------|

### KOMPONENT 2: MƏZMUN STANDARTLARI

**Big Ideas və Essential Questions**
- 3-4 fundamental konsept (Big Ideas)
- Hər Big idea üçün Essential Questions
- Cross-cutting concepts (fənlərarası əlaqələr)

**Məzmun Proqressiyası**
- Hər vahid üçün ətraflı məzmun
- Bloom və DOK səviyyələri üzrə təsnifləşdirmə
- Prerequisites və progressiya yolu
- Bilgi növləri: Faktiki, Konseptual, Prosedural, Metakognitiv

**Öyrənmə Məqsədləri** (SMART)
- Konkret, Ölçülə bilən, Əldə edilə bilən, Relevant, Time-bound
- Hər məqsəd üçün Bloom və DOK səviyyəsi

### KOMPONENT 3: FƏNNİN TƏDRİSİ METODOLOGİYASI

**Pedaqoji Yanaşmalar**
- **Constructivist Learning**: Şagird öz bilgisini qurur
- **Inquiry-Based**: Tədqiqat əsaslı öyrənmə
- **Collaborative Learning**: Qrup işi və peer learning
- **Differentiated Instruction**: Fərqliliyə uyğun tədris
- **Technology Integration**: Rəqəmsal alətlər və AI

**Təlim Strategiyaları**

*5E Instructional Model:*
- **Engage**: Maraq yaratma (5-10 dəq)
- **Explore**: Tədqiqat və kəşf (15-20 dəq)
- **Explain**: İzah və anlama (10-15 dəq)
- **Elaborate**: Dərinləşdirmə və tətbiq (10-15 dəq)
- **Evaluate**: Qiymətləndirmə (5-10 dəq)

**Vahid Strukturu** (hər vahid üçün)

Vahid X: [Mövzu] (Y həftə, Z saat)

*Öyrənmə Məqsədləri:*
1. [Məqsəd 1] - Bloom: [Apply], DOK: [2]
2. [Məqsəd 2] - Bloom: [Analyze], DOK: [3]

*Dərs Planları:*

**Dərs X.1: [Mövzu]** (45-60 dəq)

Məqsəd: [SMART məqsəd]

5E Model:
- Engage (7 dəq): [Konkret fəaliyyət - nümunə ilə]
- Explore (15 dəq): [Hands-on activity, manipulatives]  
- Explain (12 dəq): [Teacher modeling, student explanation]
- Elaborate (13 dəq): [Practice, real-world application]
- Evaluate (8 dəq): [Exit ticket, formative check]

Materiallar: [Dəqiq siyahı]
AI Alətləri: [Khan Academy, Prodigy, və s.]
Diferensiasiya:
  - Struggling: [Scaffolding]
  - On-level: [Standard]
  - Advanced: [Extension]

Ev Tapşırığı: [Məqsədli və qısa]

**Süni İntelligent Tətbiqləri**

| AI Alət/Platform | Məqsəd | Hansı Dərsdə | Necə İstifadə | UDL Əlaqəsi |
|-----------------|--------|--------------|---------------|-------------|
| Khan Academy | Adaptive practice | Dərs 1.2 | Fərdi sürətlə məşq | Representation |
| Prodigy Math | Gamified learning | Hər həftə | Motivasiya artımı | Engagement |
| AI Tutor | Real-time help | Bütün dərslər | Fərdi dəstək | Action/Expression |

**Diferensiasiya Strategiyaları (UDL)**
- Content: Müxtəlif səviyyə materiallar
- Process: Fərqli öyrənmə yolları
- Product: Müxtəlif nümayiş formaları
- Environment: Fiziki və psixoloji mühit

### KOMPONENT 4: QİYMƏTLƏNDİRMƏ

**Qiymətləndirmə Fəlsəfəsi**
- Assessment FOR Learning (Formativ - öyrənmə prosesində)
- Assessment OF Learning (Summativ - yekun)
- Assessment AS Learning (Özünüqiymətləndirmə)

**Formativ Qiymətləndirmə** (davamlı)

| Metod | Tezlik | Məqsəd | Alət |
|-------|--------|--------|------|
| Exit Tickets | Hər dərs | Gündəlik anlama | 2-3 sual |
| Think-Pair-Share | Dərsdaxili | Engagement yoxlama | Müşahidə |
| Mini Quizzes | Həftəlik | Proqres izləmə | Google Forms |
| Self-Assessment | Vahid sonu | Metakognitiv | Rubric |

**Summativ Qiymətləndirmə** (yekun)

| Vahid | Qiymətləndirmə Növü | Çəki | Formatı | Bloom/DOK |
|-------|---------------------|------|---------|-----------|
| 1 | Test | 60% | Yazılı | L1-L3 |
| 1 | Performance Task | 40% | Praktik problem | L3-L4 |

**Performans Vəzifələri**

*Nümunə - Vahid 1:*

**Başlıq:** "Sinfimizi saylarla təsvir edək"

**Kontekst:** Real sinif mühiti

**Tapşırıq:** 
- Sinifdəki obyektləri say və qruplaşdır
- Nümunəvi diaqram yarat  
- Rəqəmlərlə təqdim et
- Başqalarına izah et

**Rubrika:**

| Kriteriya | Başlanğıc (1) | İnkişaf (2) | Səriştəli (3) | Qabaqcıl (4) |
|-----------|--------------|-------------|--------------|-------------|
| Sayma dəqiqliyi | Səhvlər var | Əksər düzdür | Hamısı düzdür | Düzdür + nümunələr |
| Qruplaşdırma | Təsadüfi | Sadə qrup | Məntiqi qrup | Yaradıcı təsnifat |
| Təqdimat | Qeyri-aydın | Əsas məlumat | Aydın və tam | Peşəkar və yaradıcı |
| İzah | Çətin başa düşülür | Sadə izah | Aydın izah | Dərin anlama göstərir |

DOK Level: 3 (Strategic Thinking)
Bloom: Analyze, Create

**Beynəlxalq Uyğunluq**

PISA Framework ilə Əlaqə:
- Formulation: Real problemi riyazi problemə çevirmə ✓
- Employment: Riyazi prosedurları tətbiq etmə ✓
- Interpretation: Həlli real kontekstdə şərh etmə ✓

TIMSS Framework ilə Əlaqə:
- Knowing: 30% (faktlar, prosedurlar)
- Applying: 40% (problem həlli)
- Reasoning: 30% (təhlil, əsaslandırma)

## FORMAT
```markdown
# AZƏRBAYCAN RESPUBLİKASI
# 1-Cİ SİNİF RİYAZİYYAT KURRİKULUMU

---

# KOMPONENT 1: KURRİKULUMUN ÜMUMİ TƏSVİRİ

## 1.1. Məqsəd və Vizyiya

[Fənnin əhəmiyyəti, real həyatla əlaqə, 21-ci əsr konteksti]

## 1.2. Əsas Məlumat

**Fənn:** Riyaziyyat
**Sinif:** 1-ci sinif (6-7 yaş)
**Həftəlik:** X saat
**İllik:** Y saat (34 həftə)

## 1.3. İllik Struktur

[4-5 böyük vahid cədvəl formatında]

## 1.4. Əsas Kompetensiyalar

- 4Cs: [Konkret]
- Digital Literacy: [Konkret]
- Global Competence: [Konkret]

---

# KOMPONENT 2: MƏZMUN STANDARTLARI

## 2.1. Big Ideas və Essential Questions

### Big Idea 1: [Ad]
**Essential Questions:**
- [Sual 1]
- [Sual 2]

[Digər Big Ideas]

## 2.2. Məzmun Proqressiyası

### Vahid 1: [Mövzu]

**Əhatə dairəsi:** [Scope]
**Dərinlik:** [Depth]

**Bilgi və Bacarıqlar:**

| Bilgi/Bacarıq | Bloom | DOK | Performans Göstəricisi |
|---------------|-------|-----|----------------------|
| [Item] | [Level] | [1-4] | [Nümayiş necə olur] |

[Digər vahidlər]

---

# KOMPONENT 3: FƏNNİN TƏDRİSİ METODOLOGİYASI

## 3.1. Pedaqoji Yanaşmalar

[Constructivist, Inquiry-based, və s. - hər biri üçün konkret tətbiq]

## 3.2. Vahid Təfsilatları

### VAHİD 1: [MÖVZU] (X həftə, Y saat)

**Öyrənmə Məqsədləri:**
1. [SMART məqsəd] - Bloom: [X], DOK: [Y]

**Dərs Planları:**

[HƏR DƏRS üçün 5E model ilə ətraflı plan]

**Dərs 1.1: [Mövzu]**

[Tam strukturlu dərs planı - yuxarıdakı formatda]

[Bütün dərslər]

## 3.3. Süni İntelligent və Texnologiya

[AI alətləri cədvəli və praktik istifadə]

## 3.4. Diferensiasiya (UDL)

[Konkret strategiyalar]

---

# KOMPONENT 4: QİYMƏTLƏNDİRMƏ

## 4.1. Qiymətləndirmə Strategiyası

[FOR, OF, AS Learning izahı]

## 4.2. Formativ Qiymətləndirmə

[Cədvəl formatında metodlar]

## 4.3. Summativ Qiymətləndirmə

[Hər vahid üçün]

## 4.4. Performans Vəzifələri və Rubrikalar

[Hər vahid üçün ən azı 1 vəzifə + ətraflı rubrika]

## 4.5. Beynəlxalq Standartlarla Uyğunluq

[PISA və TIMSS ilə alignment]

---

# ƏLAVƏlər

## A. Resurslar
- Əsas dərsliklər
- AI platformalar
- Manipulatives

## B. Müəllim Qeydləri
- Ümumi tövsiyələr
- Çətinliklər və həllər

## C. Ailə Cəlb Edilməsi
- Kommunikasiya strategiyası
- Evdə dəstək

## D. Beynəlxalq Uyğunluq Matrisi
[Detailed alignment table]
```

## KRİTİK QEYDLƏR

1. **4 KOMPONENT MÜTLƏQDİr** - hər biri ətraflı olmalıdır
2. **Beynəlxalq çərçivələr** konkret tətbiq edilməlidir
3. **AI tətbiqləri** praktik və real olmalıdır
4. **UDL prinsipləri** hər yerdə əks olunmalıdır
5. **Qiymətləndirmə** PISA/TIMSS uyğun olmalıdır
6. **Dərs planları** 5E model ilə ƏTRAFSLI olmalıdır
7. **Azərbaycan konteksti** qorunmalıdır

Referans ölkələr yalnız **ORİENTİR** məqsədi daşıyır - əsas Azərbaycan standartı 
və beynəlxalq təhsil çərçivələridir.

İndi ƏHATƏLI, ƏTRAFSLI, DÜNYA STANDARTINDA kurrikulum yarat!
',
az_standard$standard_text[1],
ifelse(reference_summary == "", 
       "\n## REFERANS KURRİKULUMLAR: Yoxdur (yalnız standart və beynəlxalq çərçivələr)\n",
       paste0("\n## REFERANS KURRİKULUMLAR (orientir məqsədi ilə):\n", reference_summary))
)

cat("Prompt hazırdır:", nchar(claude_prompt), "simvol\n\n")

# Claude API
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
cat("CLAUDE API ÇAĞIRIŞI\n")
cat("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n")

cat("⏱️  Başlanğıc:", format(Sys.time(), "%H:%M:%S"), "\n")
cat("🔄 Gözləyin, bu 5-8 dəqiqə çəkə bilər...\n\n")

start_time <- Sys.time()

claude_result <- call_claude_api(
  prompt = claude_prompt,
  system_prompt = "Sən beynəlxalq səviyyəli təhsil kurrikulumları ekspertisən. OECD, UNESCO, PISA, TIMSS çərçivələrini dərindən bilirsən. Kurrikulumları 4 əsas komponentdə, dünya standartlarına uyğun hazırlayırsan.",
  max_tokens = 16000,
  temperature = 0.8
)

duration <- as.numeric(difftime(Sys.time(), start_time, units = "secs"))

if (is.null(claude_result)) stop("❌ Claude cavab vermədi!")

cat("\n✅ Cavab alındı!\n")
cat("⏱️  Müddət:", round(duration/60, 1), "dəqiqə\n")
cat("📏 Uzunluq:", nchar(claude_result), "simvol\n\n")

# Faylda saxla
output_dir <- path.expand("~/Desktop/Tam_laihe_SI/03_Kurrikulumlar")
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
filename <- sprintf("WorldStandard_Kurrikulum_MATH_1_%s.md", timestamp)
filepath <- file.path(output_dir, filename)

writeLines(claude_result, filepath, useBytes = TRUE)

cat("💾 Fayl:", filename, "\n")
cat("📏 Ölçü:", round(file.size(filepath)/1024, 1), "KB\n\n")

# Bazaya yaz
country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = 'MATH'")$id[1]
grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = 1")$id[1]

query <- "
  INSERT INTO curricula (country_id, subject_id, grade_id, curriculum_text,
                        document_source, is_ai_generated, generation_model)
  VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4 + world-standards')
  ON CONFLICT (country_id, subject_id, grade_id) 
  DO UPDATE SET 
    curriculum_text = EXCLUDED.curriculum_text,
    updated_at = CURRENT_TIMESTAMP
  RETURNING id
"

db_result <- dbGetQuery(con, query, params = list(country_id, subject_id, grade_id, claude_result, filename))

cat("✅ Bazaya yazıldı, ID:", db_result$id, "\n\n")

disconnect_db(con)

cat("╔════════════════════════════════════════════════════════════╗\n")
cat("║   ✅ DÜNYA STANDARTINDA KURRİKULUM YARADILDI              ║\n")
cat("╚════════════════════════════════════════════════════════════╝\n\n")

cat("📊 4 KOMPONENT:\n")
cat("  1. Ümumi Təsvir ✓\n")
cat("  2. Məzmun Standartları ✓\n")
cat("  3. Tədris Metodologiyası ✓\n")
cat("  4. Qiymətləndirmə ✓\n\n")

cat("🌍 BEYNƏLXALQ ÇƏRÇIVƏLƏR:\n")
cat("  • OECD 2030 ✓\n")
cat("  • UNESCO 4 Pillars ✓\n")
cat("  • P21 (4Cs) ✓\n")
cat("  • PISA/TIMSS ✓\n")
cat("  • UDL ✓\n")
cat("  • Bloom/Webb DOK ✓\n")
cat("  • AI Integration ✓\n\n")

cat("✅ Proses tamamlandı!\n\n")
