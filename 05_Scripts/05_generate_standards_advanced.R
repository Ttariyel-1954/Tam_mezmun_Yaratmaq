# =====================================================
# Qabaqcıl Multi-AI Standart Yaratma Sistemi
# Claude Sonnet 4.5 + GPT-4o (GPT-4o-mini olarsa)
# Beynəlxalq Çərçivələr və Qlobal Təhsil Liderlərinin Tövsiyələri
# =====================================================

source("05_Scripts/00_database_connection.R")
source("05_Scripts/04_ai_functions.R")

library(DBI)
library(RPostgres)
library(tidyverse)
library(httr)
library(jsonlite)

# ═════════════════════════════════════════════════════
# GPT API Funksiyaları
# ═════════════════════════════════════════════════════

get_openai_api_key <- function() {
  env_file <- "~/Desktop/Tam_laihe_SI/.env"
  env_file <- path.expand(env_file)
  
  api_key <- ""
  
  if (file.exists(env_file)) {
    env_vars <- readLines(env_file, warn = FALSE)
    key_line <- grep("OPENAI_API_KEY", env_vars, value = TRUE)
    if (length(key_line) > 0) {
      api_key <- sub(".*=\\s*", "", key_line[1])
      api_key <- gsub("[\"\']", "", api_key)
      api_key <- trimws(api_key)
    }
  }
  
  if (api_key == "") {
    api_key <- Sys.getenv("OPENAI_API_KEY")
  }
  
  return(api_key)
}

call_gpt_api <- function(prompt, system_prompt = NULL, model = "gpt-4o", 
                         max_tokens = 16000, temperature = 1.0) {
  
  api_key <- get_openai_api_key()
  
  if (api_key == "") {
    cat("⚠️  OpenAI API key tapılmadı. Yalnız Claude istifadə ediləcək.\n")
    return(NULL)
  }
  
  messages <- list()
  
  if (!is.null(system_prompt)) {
    messages <- append(messages, list(list(role = "system", content = system_prompt)))
  }
  
  messages <- append(messages, list(list(role = "user", content = prompt)))
  
  body <- list(
    model = model,
    messages = messages,
    max_tokens = max_tokens,
    temperature = temperature
  )
  
  cat("🤖 GPT-4o API-yə sorğu göndərilir...\n")
  cat("   Model:", model, "\n")
  cat("   Max tokens:", max_tokens, "\n\n")
  
  response <- tryCatch({
    POST(
      url = "https://api.openai.com/v1/chat/completions",
      add_headers(
        "Authorization" = paste("Bearer", api_key),
        "Content-Type" = "application/json"
      ),
      body = toJSON(body, auto_unbox = TRUE),
      encode = "raw"
    )
  }, error = function(e) {
    cat("❌ API Sorğusu Uğursuz:", e$message, "\n")
    return(NULL)
  })
  
  if (is.null(response)) return(NULL)
  
  if (status_code(response) != 200) {
    cat("❌ API Xətası. Status kod:", status_code(response), "\n")
    return(NULL)
  }
  
  result <- content(response, "parsed", encoding = "UTF-8")
  
  if (!is.null(result$choices) && length(result$choices) > 0) {
    text <- result$choices[[1]]$message$content
    cat("✅ Cavab alındı. Uzunluq:", nchar(text), "simvol\n\n")
    return(text)
  } else {
    cat("❌ Cavabda mətn tapılmadı\n")
    return(NULL)
  }
}

# ═════════════════════════════════════════════════════
# Beynəlxalq Təhsil Çərçivələri və Tövsiyələr
# ═════════════════════════════════════════════════════

GLOBAL_EDUCATION_FRAMEWORK <- "
# BEYNƏLXALQ TƏHSİL STANDARTLARI VƏ ÇƏRÇİVƏLƏRİ

## 1. OECD LEARNING COMPASS 2030

### Transformative Kompetensiyalar
- **Creating New Value** (Yeni dəyər yaratmaq)
  - İnnovasiya və yaradıcılıq
  - Adaptivlik və çeviklik
  - İnkişaf mindset

- **Reconciling Tensions & Dilemmas** (Ziddiyyətləri həll etmək)
  - Sistemli düşüncə
  - Çoxmərkezli perspektivlər
  - Mürəkkəbliyi idarə etmə

- **Taking Responsibility** (Məsuliyyət götürmək)
  - Özünütənzimləmə
  - Empatiya və şəfqət
  - Etik düşüncə

### AAR Dövrü (Agency-Action-Reflection)
- **Anticipation**: Gələcəyi təsəvvür etmə və planlaşdırma
- **Action**: Məsuliyyətli hərəkət etmə
- **Reflection**: Təhlil və öyrənmə

## 2. UNESCO - FOUR PILLARS OF EDUCATION

### Dörd Əsas Sütun
1. **Learning to Know** (Bilməyi öyrənmək)
   - Tənqidi düşüncə və anlama
   - Öyrənməyi öyrənmə
   - Biliklər arasında əlaqələr

2. **Learning to Do** (Etməyi öyrənmək)
   - Praktik bacarıqlar
   - Problem həll etmə
   - Peşəkar səriştə

3. **Learning to Be** (Olmağı öyrənmək)
   - Şəxsiyyət inkişafı
   - Kreativlik və muxtar düşüncə
   - Mənəvi və etik dəyərlər

4. **Learning to Live Together** (Birlikdə yaşamağı öyrənmək)
   - Əməkdaşlıq və kommunikasiya
   - Mədəniyyətlərarası anlayış
   - Qlobal vətəndaşlıq

## 3. PARTNERSHIP FOR 21ST CENTURY LEARNING (P21)

### Learning & Innovation Skills (4Cs)
- **Critical Thinking** (Tənqidi Düşüncə)
  - Məntiqli əsaslandırma
  - Sistemli analiz
  - Qərar vermə

- **Communication** (Kommunikasiya)
  - Verbal və yazılı ifadə
  - Dinləmə bacarıqları
  - Multimedia təqdimat

- **Collaboration** (Əməkdaşlıq)
  - Komanda işi
  - Liderlik
  - Kollektiv problemlərin həlli

- **Creativity** (Yaradıcılıq)
  - İnnovasiya
  - İcad və dizayn
  - Risk götürmə

### Information, Media & Technology Skills
- İnformasiya savadlılığı
- Media savadlılığı
- ICT savadlılığı

### Life & Career Skills
- Çeviklik və adaptasiya
- İnisiyativ və öz-özünə idarə
- Sosial və mədəniyyətlərarası bacarıqlar
- Məhsuldarlıq və hesabatlılıq
- Liderlik və məsuliyyət

## 4. PISA 2025 FRAMEWORK

### Global Competence Çərçivəsi
- **Qlobal məsələləri araşdırmaq**
  - Məlumat mənbələrini qiymətləndirmə
  - Fərqli perspektivləri anlama
  - Qlobal əlaqələri təhlil etmə

- **Fərqli perspektivləri anlamaq və qiymətləndirmək**
  - Mədəni davranışları şərh etmə
  - Stereotipləri tanıma
  - Çoxmənalılıqla işləmə

- **Müxtəlif mədəniyyətlərlə qarşılıqlı əlaqə**
  - Uyğun ünsiyyət
  - Empatiya və hörmət
  - Fərqlilikləri qiymətləndirmə

- **Kollektiv rifahlıq üçün hərəkət**
  - Şəxsi və kollektiv məsuliyyət
  - İnnovasiya və problemlərin həlli
  - Davamlı inkişaf

### Cognitive Skills (PISA 2022 Mathematics)
- **Formulation**: Real problemləri riyazi problemlərə çevirmə
- **Employment**: Riyazi prosedurları yerinə yetirmə
- **Interpretation**: Riyazi həlləri real kontekstdə şərh etmə

## 5. TIMSS 2023 ASSESSMENT FRAMEWORK

### Cognitive Domains
- **Knowing** (Bilmək) - 35%
  - Recall (Xatırlamaq)
  - Recognize (Tanımaq)
  - Compute (Hesablamaq)
  - Retrieve (Çıxarmaq)
  - Measure (Ölçmək)
  - Classify/Order (Təsnifləşdirmək)

- **Applying** (Tətbiq etmək) - 40%
  - Determine (Müəyyənləşdirmək)
  - Represent/Model (Təmsil etmək/Modelləşdirmək)
  - Implement (Həyata keçirmək)

- **Reasoning** (Məntiqi əsaslandırma) - 25%
  - Analyze (Təhlil etmək)
  - Integrate/Synthesize (İnteqrasiya/Sintez)
  - Evaluate (Qiymətləndirmək)
  - Draw Conclusions (Nəticə çıxarmaq)
  - Generalize (Ümumiləşdirmək)
  - Justify (Əsaslandırmaq)

## 6. WEBB'S DEPTH OF KNOWLEDGE (DOK)

### Dərinlik Səviyyələri
**Level 1: Recall & Reproduction**
- Faktları xatırlamaq
- Əsas prosedurları yerinə yetirmək
- Sadə nümunələri tanımaq

**Level 2: Skills & Concepts**
- Konseptləri anlamaq və tətbiq etmək
- İki və ya daha çox addımlı problemləri həll etmək
- Məlumatları təşkil etmək

**Level 3: Strategic Thinking**
- Məntiqi əsaslandırma
- Planlaşdırma və konstruksiya
 Abstrakt düşüncə
- Kompleks problemlərin həlli

**Level 4: Extended Thinking**
- Araşdırma və dizayn
- Müxtəlif mənbələrdən sintez
- Real dünya tətbiqləri
- Orijinal işlər yaratmaq

## 7. BLOOM'UN YENİLƏNMİŞ TAKSONOMİYASI (2001)

### Cognitive Process Dimension
1. **Remember** (Xatırlamaq) - Recognizing, Recalling
2. **Understand** (Anlamaq) - Interpreting, Exemplifying, Classifying, Summarizing, Inferring, Comparing, Explaining
3. **Apply** (Tətbiq etmək) - Executing, Implementing
4. **Analyze** (Təhlil etmək) - Differentiating, Organizing, Attributing
5. **Evaluate** (Qiymətləndirmək) - Checking, Critiquing
6. **Create** (Yaratmaq) - Generating, Planning, Producing

### Knowledge Dimension
- Factual Knowledge (Faktiki bilgi)
- Conceptual Knowledge (Konseptual bilgi)
- Procedural Knowledge (Prosedural bilgi)
- Metacognitive Knowledge (Metakognitiv bilgi)

## 8. UNIVERSAL DESIGN FOR LEARNING (UDL)

### Üç Prinsip
**1. Engagement (Multiple Means of Engagement)**
- Maraq və motivasiyanı artırmaq
- Səy və təkidi dəstəkləmək
- Özünütənzimləməni inkişaf etdirmək

**2. Representation (Multiple Means of Representation)**
- İdrak üçün seçimlər təqdim etmək
- Dil və simvollar üçün seçimlər
- Anlama üçün seçimlər

**3. Action & Expression (Multiple Means of Action & Expression)**
- Fiziki fəaliyyət üçün seçimlər
- İfadə və kommunikasiya üçün seçimlər
- Icraçı funksiyalar üçün seçimlər

## 9. CONSTRUCTIVIST LEARNING THEORY

### Əsas Prinsiplər
- **Aktiv öyrənmə**: Şagirdlər bilgiləri passiv almır, aktiv qururlar
- **Sosial konstruksiya**: Öyrənmə sosial qarşılıqlı əlaqə vasitəsilə baş verir
- **Scaffolding**: Müvəqqəti dəstək strukturları
- **Zone of Proximal Development (ZPD)**: Şagirdin hazırkı və potensial səviyyəsi arası məsafə
- **Inquiry-based learning**: Tədqiqat əsaslı öyrənmə

## 10. STEM/STEAM TƏHSİLİ

### STEAM Komponentləri
- **Science**: Elmi metodologiya və tədqiqat
- **Technology**: Digital savadlılıq və alətlər
- **Engineering**: Dizayn düşüncəsi və problem həlli
- **Arts**: Yaradıcılıq və innovasiya
- **Mathematics**: Kəmiyyət əsaslandırma və modellər

### Engineering Design Process
1. Ask (Soruşmaq) - Problemi müəyyənləşdirmək
2. Imagine (Təsəvvür etmək) - Həllər üzərində beyin fırtınası
3. Plan (Planlaşdırmaq) - Ən yaxşı həlli seçmək
4. Create (Yaratmaq) - Prototipi qurmaq
5. Test & Improve (Test və təkmilləşdirmə) - Təkmilləşdirmək

## 11. COMPUTATIONAL THINKING

### Əsas Konseptlər
- **Decomposition** (Parçalanma): Problemləri kiçik hissələrə bölmə
- **Pattern Recognition** (Nümunə tanıma): Oxşarlıqları tapmaq
- **Abstraction** (Abstraksiya): Lazımsız detalları çıxarmaq
- **Algorithms** (Alqoritmlər): Addım-addım həll yolları

## 12. SÜNİ İNTELLEKT TƏHSİLDƏ

### AI Savadlılığı Çərçivəsi (AI4K12)
**5 Big Ideas:**
1. **Perception** (Qavrayış): Kompüterlər dünyanı sensörlar vasitəsilə qəbul edir
2. **Representation & Reasoning** (Təmsil və məntiqi əsaslandırma): AI bilgiləri təmsil edir və onlardan nəticələr çıxarır
3. **Learning** (Öyrənmə): Kompüterlər məlumatlardan öyrənə bilir
4. **Natural Interaction** (Təbii qarşılıqlı əlaqə): İnsanlar və AI sistemləri arasında təbii ünsiyyət
5. **Societal Impact** (Cəmiyyətə təsir): AI cəmiyyəti necə dəyişdirir

### AI Tətbiqləri Təhsildə
- **Personalized Learning** (Fərdiləşdirilmiş öyrənmə)
  - Adaptiv öyrənmə platformaları
  - İntelligent tutoring sistemləri
  - Öyrənmə analitikası

- **Assessment & Feedback** (Qiymətləndirmə və geri bildiriş)
  - Avtomatik qiymətləndirmə
  - Real-vaxt geri bildiriş
  - Predictive analitika

- **Content Creation** (Məzmun yaradılması)
  - AI-generated öyrənmə materialları
  - Virtual laboratoriyalar
  - Simulyasiyalar

- **Administrative Efficiency** (İnzibati səmərəlilik)
  - Vaxt planlaşdırması
  - Resurs bölgüsü
  - Proqnozlaşdırma

## 13. GROWTH MINDSET (Carol Dweck)

### Əsas Prinsiplər
- **Zəka inkişaf edə bilən bir keyfiyyətdir**
- **Səy və təkid önəmlidir**
- **Səhvlər öyrənmə imkanlarıdır**
- **Çətinliklər inkişaf üçün lazımdır**
- **Başqalarının uğuru ilham mənbəyidir**

### Təhsildə Tətbiq
- Prosesi qiymətləndirmək, nəticəni yox
- \"Hələ\" sözündən istifadə
- Çağırışları qucaqlamaq
- Geri bildirməni böyümə üçün istifadə etmək

## 14. FORMATIVE ASSESSMENT (Dylan Wiliam)

### 5 Key Strategies
1. **Clarifying learning intentions and success criteria**
2. **Engineering effective discussions and activities**
3. **Providing feedback that moves learning forward**
4. **Activating students as owners of their own learning**
5. **Activating students as resources for one another**

## 15. BACKWARDS DESIGN (Wiggins & McTighe)

### Üç Mərhələ
**Stage 1**: Identify Desired Results (İstənilən nəticələri müəyyənləşdirmək)
- Enduring Understandings (Davamlı anlayışlar)
- Essential Questions (Əsas suallar)
- Knowledge & Skills (Bilgi və bacarıqlar)

**Stage 2**: Determine Acceptable Evidence (Qəbuledilən sübutları müəyyənləşdirmək)
- Performance Tasks
- Other Evidence
- Student self-assessment

**Stage 3**: Plan Learning Experiences (Öyrənmə təcrübələrini planlaşdırmaq)
- WHERETO elements

## 16. INTERNATIONAL BACCALAUREATE (IB) APPROACHES

### Learner Profile
- Inquirers (Tədqiqatçılar)
- Knowledgeable (Məlumatlı)
- Thinkers (Düşünənlər)
- Communicators (Kommunikatorlar)
- Principled (Prinsipial)
- Open-minded (Açıq fikirli)
- Caring (Qayğıkeş)
- Risk-takers (Risk götürənlər)
- Balanced (Balanslaşdırılmış)
- Reflective (Düşünən)

### Approaches to Learning (ATL)
- Thinking skills
- Communication skills
- Social skills
- Self-management skills
- Research skills

## 17. SINGAPORE MATHEMATICS FRAMEWORK

### Mərkəzdə Problem Həll Etmə
**Metacognition** - Öz düşüncəsini idarə etmə

**Processes**:
- Reasoning
- Communication
- Connections
- Applications & Modeling
- Thinking skills & Heuristics

**Concepts**:
- Numerical
- Algebraic
- Geometric
- Statistical
- Probabilistic
- Analytical

**Skills**:
- Numerical calculation
- Algebraic manipulation
- Spatial visualization
- Data analysis
- Measurement
- Use of mathematical tools
- Estimation

**Attitudes**:
- Interest
- Appreciation
- Confidence
- Perseverance

## 18. FINNISH EDUCATION PRINCIPLES

### Əsas Prinsiplər
- **Equity və Excellence**: Hər kəs üçün keyfiyyətli təhsil
- **Trust & Responsibility**: Müəllimlərə etibar
- **Less is More**: Daha az test, daha çox öyrənmə
- **Well-being**: Şagird rifahı prioritetdir
- **Playful Learning**: Oyunla öyrənmə
- **Phenomenon-based Learning**: Fenomen əsaslı öyrənmə

## 19. SUSTAINABLE DEVELOPMENT GOALS (SDGs) TƏHSİLDƏ

### SDG 4: Quality Education
- Inclusive və equitable keyfiyyətli təhsil
- Lifelong öyrənmə imkanları
- Education for Sustainable Development (ESD)
- Global Citizenship Education (GCED)

## 20. ASSESSMENT LITERACY

### Qiymətləndirmə Növləri
- **Assessment OF Learning** (Öyrənmənin qiymətləndirilməsi): Summativ
- **Assessment FOR Learning** (Öyrənmə üçün qiymətləndirmə): Formativ
- **Assessment AS Learning** (Öyrənmə kimi qiymətləndirmə): Özünüqiymətləndirmə
"

# ═════════════════════════════════════════════════════
# Standart Strukturu Çərçivəsi
# ═════════════════════════════════════════════════════

STANDARD_STRUCTURE_FRAMEWORK <- "
# ƏHATƏLI TƏHSİL STANDARTI STRUKTURU

Effektiv bir təhsil standartı aşağıdakı əsas komponentləri əhatə etməlidir:

## 1. STANDART STRUKTURİNUN ƏSAS KOMPONENTLƏRİ

### A. VIZYIYA VƏ FəLSƏFƏ
- Fənnin əsas məqsədi və əhəmiyyəti
- Uzunmüddətli nəzərdə tutulan nəticələr
- Fənnin cəmiyyətdə və fərdi inkişafda rolu
- 21-ci əsr ehtiyaclarına cavab

### B. ƏSAS KOMPETENSIYALAR
**Fənn-spesifik kompetensiyalar:**
- Fənnə aid unikal bilik və bacarıqlar
- Fundamental konseptlər və prinsiplər
- Fənn metodologiyası

**Kənar-fənni kompetensiyalar (Transferable Skills):**
- 4C-lər: Critical thinking, Communication, Collaboration, Creativity
- Digital savadlılıq
- Informasiya savadlılığı
- Metakognitiv bacarıqlar
- Özünütənzimləmə

**Dəyərlər və Münasibətlər:**
- Etik düşüncə
- Sosial məsuliyyət
- Mədəni həssaslıq
- Qlobal vətəndaşlıq
- Ekoloji şüur

### C. MƏZMUN STANDARTLARI (Content Standards)

**Big Ideas (Böyük İdeyalar):**
- Fənnin əsas konseptləri
- Fundamental prinsiplər
- Mühüm nəzəriyyələr və modellər
- Fənlər arası əlaqələr

**Essential Questions (Əsas Suallar):**
- Tədqiqatı istiqamətləndirən suallar
- Dərin anlamanı təşviq edən suallar
- Real dünya əlaqəli suallar

**Knowldge & Skills Progression (Bilgi və Bacarıq Proqressiyası):**
- Təməldən mürəkkəbə ardıcıllıq
- Vertikal uyğunlaşma (siniflər arası)
- Horizontal uyğunlaşma (fənlər arası)
- Spiralvari kurikulum yanaşması

### D. PERFORMative STANDARTLAR (Performance Standards)

**Öyrənmə Məqsədləri (Learning Objectives):**
- SMART format (Specific, Measurable, Achievable, Relevant, Time-bound)
- Bloom Taksonomiyası üzrə səviyyələndirilmiş
- Webb DOK səviyyələrinə uyğun
- Müşahidə edilə bilən və ölçülə bilən

**Performans Gözləntisi (Performance Expectations):**
- Nə bilməli (Know)
- Nə edə bilməli (Do)
- Necə düşünməli (Think)
- Necə davranmalı (Be)

**Proficiency Levels (Səriştə Səviyyələri):**
- Başlanğıc səviyyə
- İnkişaf etməkdə
- Səriştəli
- Qabaqcıl/Mükəmməl

### E. QİYMƏTLƏNDİRMƏ STANDARTLARI

**Qiymətləndirmə Prinsipləri:**
- Validity (Etibarlılıq) - Nəyin ölçüldüyü
- Reliability (Dəqiqlik) - Nəticələrin ardıcıllığı
- Fairness (Ədalət) - Bütün şagirdlər üçün ədalətlilik
- Transparency (Şəffaflıq) - Aydın meyarlar

**Qiymətləndirmə Növləri:**
- Formativ: Davam edən, tənzimləyici
- Summativ: Yekun, ölçücü
- Diagnostic: Başlanğıc səviyyəni müəyyənləşdirmə
- Performans-əsaslı: Real vəzifələr
- Portfolio: Proqres nümayişi

**Assessment Methods:**
- Traditional tests və quizlər
- Performance tasks
- Projects və presentations
- Portfolios
- Self və peer assessment
- Observations

### F. TƏDRİS STRATEGİYALARI

**Recommended Pedagogies:**
- Inquiry-based learning
- Project-based learning
- Problem-based learning
- Collaborative learning
- Experiential learning
- Blended learning

**Differentiation Strategies:**
- Content differentiation
- Process differentiation
- Product differentiation
- Learning environment differentiation

**Technology Integration:**
- Digital tools və platformalar
- AI-powered öyrənmə vasitələri
- Virtual və augmented reality
- Computational thinking

### G. DİFFERENSİYALAŞDIRMA VƏ İNKLYUZİVLİK

**Universal Design for Learning:**
- Multiple means of representation
- Multiple means of action and expression
- Multiple means of engagement

**Special Considerations:**
- English Language Learners (ELL)
- Students with disabilities
- Gifted and talented
- Socio-economically disadvantaged

### H. RESURLAR VƏ DƏSTƏK

**Təlim Materialları:**
- Əsas dərsliklər və referanslar
- Əlavə oxu materialları
- Digital resurslar
- Manipulatives və praktik materiallar

**Peşəkar İnkişaf:**
- Müəllim təlimləri
- Kollaborativ öyrənmə icmaları
- Mentorluq proqramları

### I. REAL DÜNYA ƏLAQƏLƏRİ

**Authenticity:**
- Real həyat tətbiqləri
- Karyera əlaqələri
- İcma cəlb edilməsi
- Təcrübə imkanları

**Cross-curricular Connections:**
- Digər fənlərlə inteqrasiya
- Interdisciplinary projectlər
- Thematic units

### J. MƏDƏNİ VƏ KONTEKST UYĞUNLUĞU

**Local Context:**
- Milli dəyərlər
- Mədəni xüsusiyyətlər
- Yerli resurslar və imkanlar
- Cəmiyyətin ehtiyacları

**Global Perspective:**
- Beynəlxalq standartlara uyğunluq
- Qlobal məsələlərə həssaslıq
- Mədəniyyətlərarası anlayış

## 2. STANDART YAZILMASINDA KEYFİYYƏT MƏYARLARİ

### Clarity (Aydınlıq)
- Dəqiq və birmənalı dil
- Texniki terminlərin izahı
- Strukturlaşdırılmış və məntiqi təşkil

### Coherence (Uyğunluq)
- Daxili ardıcıllıq
- Vertikal uyğunlaşma (siniflər arası)
- Horizontal uyğunlaşma (fənlər arası)

### Rigor (Ciddilik)
- Yüksək gözləntiləri əks etdirir
- Dərin düşüncəni tələb edir
- Higher-order thinking skills (HOTS)

### Relevance (Müasillik)
- Şagirdlərin həyatı üçün əhəmiyyətli
- Real dünya problemlərinə əlaqəli
- Gələcək ehtiyacları nəzərə alır

### Flexibility (Çeviklik)
- Müxtəlif tədris yanaşmalarına açıqdır
- Diferensiasiyaya imkan verir
- Lokal adaptasiyaya uyğun

### Measurability (Ölçülə bilənlik)
- Müşahidə edilə bilən davranışlar
- Aydın performans indikatorları
- Qiymətləndiriləbilənlik

## 3. STANDARTLARIN KURRİKULUM və DƏRSLİK ÜÇÜ HAZIRLIĞI

### Kurrikulum Yazıçıları üçün:
- Aydın məqsəd və nəticə göstəriciləri
- Ardıcıllıq və strukturlaşdırma
- Zaman təxminləri və resurs ehtiyacları
- Qiymətləndirmə meyarları və rubrikalar

### Dərslik Müəllifləri üçün:
- Əhatə edilməli mövzular və konseptlər
- Bilgilərin dərinliyi və genişliyi
- Nümunə və tapşırıq növləri
- Vizual və praktik materiallar ehtiyacı
- Proqressiya və təkrar strategiyaları

### Müəllimlər üçün:
- Nə öyrətməli (What)
- Niyə öyrətməli (Why)
- Necə öyrətməli (How - tövsiyələr)
- Necə qiymətləndirməli (Assessment)

## 4. İNNOVASİYA VƏ GƏLƏCƏYƏ BAXIŞ

### Emerging Trends
- AI və Machine Learning
- Data Science və Analytics
- Biotechnology və Genetics
- Climate Change və Sustainability
- Space exploration
- Quantum computing

### Future-Ready Skills
- Adaptability
- Resilience
- Continuous learning
- Digital citizenship
- Ethical reasoning in tech
- Systems thinking

## 5. DAVAМLI TƏKMİLLƏŞDİRMƏ

### Review və Revision Cycle
- Müntəzəm yenilənmə qrafiki
- Stakeholder feedback mexanizmləri
- Data-driven decision making
- Evidence-based təkmilləşdirmə

### Quality Assurance
- Ekspert review
- Pilot testing
- Alignment studies
- Impact evaluation
"

# ═════════════════════════════════════════════════════
# Multi-AI Standart Yaratma Funksiyası
# ═════════════════════════════════════════════════════

generate_standard_multi_ai <- function(con, subject_code, grade_num,
                                       country_codes = c("FI", "SG", "EE", "JP", "CA", "KR", "GB")) {
  
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   QABAQCIL MULTİ-AI STANDART YARATMA                      ║\n")
  cat("║   Claude Sonnet 4.5 + GPT-4o                              ║\n")
  cat("║   Beynəlxalq Çərçivələr + Qlobal Best Practices          ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n\n")
  
  # Fənn və sinif məlumatı
  subject <- dbGetQuery(con, "SELECT name_az, name_en FROM subjects WHERE code = $1", 
                       params = list(subject_code))
  grade <- dbGetQuery(con, "SELECT level_az, level_en FROM grades WHERE grade_number = $1", 
                     params = list(grade_num))
  
  cat("📋 Parametrlər:\n")
  cat("   Fənn:", subject$name_az, "(", subject$name_en, ")\n")
  cat("   Sinif:", grade$level_az, "(", grade$level_en, ")\n")
  cat("   AI Modellər: Claude Sonnet 4.5, GPT-4o\n")
  cat("   Referans ölkələr:", length(country_codes), "\n\n")
  
  # Referans ölkələrin standartlarını topla
  cat("📚 ADDIM 1: Referans ölkələrin standartlarını toplayırıq...\n\n")
  
  standards_text <- ""
  found_count <- 0
  
  for (country_code in country_codes) {
    std <- dbGetQuery(con, "
      SELECT st.standard_text, c.name_az, c.name_en, c.specialty
      FROM standards st
      JOIN countries c ON st.country_id = c.id
      JOIN subjects s ON st.subject_id = s.id
      JOIN grades g ON st.grade_id = g.id
      WHERE c.code = $1 AND s.code = $2 AND g.grade_number = $3
      AND st.is_ai_generated = FALSE
    ", params = list(country_code, subject_code, grade_num))
    
    if (nrow(std) > 0) {
      cat("  ✓", std$name_az, "-", std$specialty, "\n")
      
      standards_text <- paste0(standards_text, "\n\n")
      standards_text <- paste0(standards_text, "═══════════════════════════════════════════════════\n")
      standards_text <- paste0(standards_text, "## ", std$name_az, " (", std$name_en, ")\n")
      standards_text <- paste0(standards_text, "**Xüsusiyyət:** ", std$specialty, "\n")
      standards_text <- paste0(standards_text, "═══════════════════════════════════════════════════\n\n")
      standards_text <- paste0(standards_text, std$standard_text, "\n")
      
      found_count <- found_count + 1
    } else {
      cat("  ⚠️ ", country_code, "- standart tapılmadı\n")
    }
  }
  
  cat("\n  Cəmi:", found_count, "/", length(country_codes), "ölkə\n\n")
  
  if (found_count < 3) {
    cat("❌ Kifayət qədər referans standart tapılmadı! (Minimum 3 lazımdır)\n")
    return(NULL)
  }
  
  # CLAUDE PROMPT - Əsas standart yaratma
  cat("🤖 ADDIM 2: Claude Sonnet 4.5 ilə əsas standart yaradılır...\n\n")
  
  claude_prompt <- sprintf("
# TAPŞİRIQ: BEYNƏLXALQ SƏVİYYƏDƏ ƏHATƏLI TƏHSİL STANDARTI HAZIRLAMAQ

## KONTEKST

Azərbaycan Respublikası üçün **%s fənni, %s** üçün:
- Beynəlxalq standartlara uyğun
- Müasir pedaqoji elmə əsaslanan
- Dərslik və kurrikulum yazılması üçün tam hazır
- Süni intellekt tətbiqlərini nəzərə alan
**ƏHATƏLI və YÜKSƏYİ KEYFİYYƏTLİ** təhsil standartı hazırlamalısan.

## ƏSAS MƏLUMATLAR

### 1. BEYNƏLXALQ TƏHSİL ÇƏRÇİVƏSİ VƏ TÖVSİYƏLƏR

%s

### 2. STANDART STRUKTUR ÇƏRÇİVƏSİ

%s

### 3. REFERANS ÖLKƏLƏR STANDARTLARI

%s

## KRİTİK TƏLİMAT

Bu standart **MÜTLƏQİSTİFADƏYƏ HAZIР VƏ PRAKTIK** olmalıdır:

**DƏRSLIK MÜƏLLİFLƏRİ ÜÇÜN:**
- Hansı mövzuların və konseptlərin əhatə edilməli olduğu AÇIQ göstərilməlidir
- Bilgilərin dərinliyi və genişliyi (scope və sequence) DƏQİQ müəyyənləşdirilməlidir
- Nümunə və tapşırıq növləri haqqında TƏLİMAT olmalıdır
- Proqressiya və spiralvari quruluş AYDIN göstərilməlidir

**KURRİKULUM YAZÇILARI ÜÇÜN:**
- Öyrənmə məqsədləri və nəticələri ÖLÇÜLƏ BİLƏN olmalıdır
- Qiymətləndirmə meyarları və performans səviyyələri DƏQİQ olmalıdır
- Zaman təxminləri və ardıcıllıq PLANLANAN olmalıdır

**MÜƏLLIMLƏR ÜÇÜN:**
- NƏ öyrətməli (məzmun)
- NİYƏ öyrətməli (məqsəd və əhəmiyyət)
- NECƏ öyrətməli (pedaqoji tövsiyələr)
- NECƏ qiymətləndirməli (assessment)
Hamısı AÇIQ şəkildə izah edilməlidir.

**MÜHƏMİSTLƏRİ:**
1. **21-ci əsr bacarıqları** (4Cs) inteqrasiya edilməli
2. **Beynəlxalq standartlar** (PISA, TIMSS, OECD) əks etdirilməli
3. **Bloom Taksonomiyası və Webb DOK** istifadə edilməli
4. **Süni intellekt** tətbiqləri geniş əks etdirilməli
5. **UDL prinsipləri** nəzərə alınmalı
6. **Growth Mindset** və metakognitiv bacarıqlar daxil edilməli
7. **STEAM yanaşması** (fənlərarası əlaqələr)
8. **Computational Thinking** elementləri
9. **Global Citizenship** və davamlı inkişaf
10. **Azərbaycan konteksti** və milli dəyərlər qorunmalı

## FORMAT

Cavabını bu strukturda hazırla:
```markdown
# AZƏRBAYCAN RESPUBLİKASI
# %s FƏNNİ TƏHSİL STANDARTI
## %s

---

# BÖL1: VİZİYA VƏ FƏSƏFƏ

## 1.1. Fənnin Əhəmiyyəti və Məqsədi

### Niyə Bu Fənn Vacibdir?
[Fənnin real həyatda, karyerada, şəxsi inkişafda, cəmiyyətdə rolu]

### İl Sonu Vizyası
[Şagirdlərin il sonunda necə olması gözlənilir - biliklər, bacarıqlar, dəyərlər]

### 21-ci Əsr Kontekstində Fənn
[Müasir dünyada bu fənnin önəmi, gələcək peşələrlə əlaqə]

### Beynəlxalq Uyğunluq
[PISA, TIMSS, OECD standartları ilə əlaqə]

## 1.2. Əsas Kompetensiyalar

### A. Fənn-Spesifik Kompetensiyalar
[Bu fənnə xas unikal bilgi və bacarıqlar]

| Kompetensiya | Təsvir | Əhəmiyyət | Proqressiya |
|-------------|--------|-----------|-------------|
| [Kompetensiya 1] | [Nədir] | [Niyə vacibdir] | [Necə inkişaf edir] |
| [Kompetensiya 2] | [Nədir] | [Niyə vacibdir] | [Necə inkişaf edir] |
[...]

### B. Kənar-Fənni Kompetensiyalar (21st Century Skills)

**Critical Thinking (Tənqidi Düşüncə)**
- [Konkret bacarıqlar bu fənndə necə inkişaf edir]
- [Nümunə fəaliyyətlər]

**Communication (Kommunikasiya)**
- [Konkret bacarıqlar]
- [Nümunə fəaliyyətlər]

**Collaboration (Əməkdaşlıq)**
- [Konkret bacarıqlar]
- [Nümunə fəaliyyətlər]

**Creativity (Yaradıcılıq)**
- [Konkret bacarıqlar]
- [Nümunə fəaliyyətlər]

**Digital Literacy**
- [Konkret bacarıqlar və alətlər]

**Information Literacy**
- [Məlumatla işləmə bacarıqları]

**Metacognitive Skills**
- [Öz öyrənməsini idarə etmə]

### C. Dəyərlər və Münasibətlər

| Dəyər/Münasibət | Necə Formalaşdırılır | Nümunələr |
|----------------|---------------------|-----------|
| Tənqidi düşüncə | [Metod] | [Nümunə] |
| Əməkdaşlıq ruhu | [Metod] | [Nümunə] |
| Etik davranış | [Metod] | [Nümunə] |
| Qlobal vətəndaşlıq | [Metod] | [Nümunə] |
| Ekoloji şüur | [Metod] | [Nümunə] |
[Azərbaycan milli dəyərləri]

---

# BÖLMƏ 2: MƏZMUN STANDARTLARI

## 2.1. Big Ideas (Böyük İdeyalar)

[Bu fənndə 3-5 fundamental konsept/ideya]

### Big Idea 1: [Ad]

**Əsas Konsept:**
[Fundamental anlamanın təsviri]

**Niyə Vacibdir:**
[Real həyatda əhəmiyyəti]

**Əlaqəli Konseptlər:**
- [Konsept 1]
- [Konsept 2]
[...]

**Misunderstandings (Tez-tez səhvlər):**
- [Səhv anlama 1] → [Düzgün anlama]
- [Səhv anlama 2] → [Düzgün anlama]

### Big Idea 2: [Ad]
[Yuxarıdakı format]

[...]

## 2.2. Essential Questions (Əsas Suallar)

[Dərin düşüncəni təşviq edən, tədqiqatı istiqamətləndirən suallar]

1. **[Sual 1]**
   - Niyə bu sual vacibdir: [İzah]
   - Necə araşdırılır: [Metod]
   - Gözlənilən cavab səviyyələri: [Səviyyələr]

2. **[Sual 2]**
[...]

## 2.3. Məzmun Sahələri və Bilgi Proqressiyası

### Məzmun Sahəsi 1: [Ad]

**Scope (Əhatə dairəsi):**
[Bu sahədə nə öyrədilir - mövzular siyahısı]

**Depth (Dərinlik):**
[Hər mövzu nə qədər dərindən öyrədilir]

**Sequence (Ardıcıllıq):**
[Hansı ardıcıllıqla öyrədilir və niyə]

**Detailed Content:**

| Mövzu | Alt-mövzular | Bilgi Dərinliyi (DOK) | Bloom Səviyyəsi | Təxmini Saat |
|-------|-------------|---------------------|----------------|--------------|
| [Mövzu 1] | [Alt-mövzular] | [DOK 1/2/3/4] | [Remember/Understand/Apply/Analyze/Evaluate/Create] | [X saat] |
| [Mövzu 2] | [Alt-mövzular] | [DOK] | [Bloom] | [X saat] |
[...]

**Vacib Faktlar və Konseptlər:**
- [Faktlar siyahısı - şagirdlər bunları BİLMƏLİdirlər]

**Prosedural Biliklər:**
- [Prosedurlar - şagirdlər bunları EDƏEƏ BİLMƏLİdirlər]

**Konseptual Anlama:**
- [Konseptlər - şagirdlər bunları ANLAMALIDIRLƏR]

**Real Həyat Tətbiqləri:**
- [Bu mövzu real həyatda harada istifadə olunur]

**Fənlər-arası Əlaqələr:**
- [Başqa fənlərlə əlaqələr]

### Məzmun Sahəsi 2: [Ad]
[Yuxarıdakı format təkrarlanır]

[HƏR məzmun sahəsi üçün]

## 2.4. Bilgi və Bacarıqlar Matrisi

| Bilgi/Bacarıq | Cognitive Level (Bloom) | DOK Level | Performans Göstəricisi |
|--------------|----------------------|-----------|----------------------|
| [Bilgi 1] | [Bloom səviyyəsi] | [1/2/3/4] | [Şagird necə nümayiş etdirə bilər] |
| [Bacarıq 1] | [Bloom] | [DOK] | [Performans təsviri] |
[...]

---

# BÖLMƏ 3: PERFORMANS STANDARTLARI

## 3.1. Öyrənmə Məqsədləri (SMART Format)

### Məzmun Sahəsi 1 üçün Məqsədlər

**Məqsəd 1:**
- **Specific**: [Dəqiq nə öyrəniləcək]
- **Measurable**: [Necə ölçüləcək]
- **Achievable**: [Realistikdir]
- **Relevant**: [Niyə vacibdir]
- **Time-bound**: [Zaman çərçivəsi]
- **Bloom Level**: [Remember/Understand/Apply/Analyze/Evaluate/Create]
- **DOK Level**: [1/2/3/4]
- **Assessment Method**: [Necə qiymətləndiriləcək]

**Məqsəd 2:**
[...]

[HƏR məzmun sahəsi üçün məqsədlər]

## 3.2. Performans Gözləntisi

### Şagirdlər NƏ BİLMƏLİdirlər (Know)

| Bilgi Növü | Konkret Məzmun | Səviyyə | Nümunə |
|-----------|---------------|---------|--------|
| Faktiki | [Konkret faktlar] | [Bloom] | [Nümunə sual] |
| Konseptual | [Konseptlər] | [Bloom] | [Nümunə sual] |
| Prosedural | [Prosedurlar] | [Bloom] | [Nümunə vəzifə] |
| Metakognitiv | [Strategiyalar] | [Bloom] | [Nümunə refleksiya] |

### Şagirdlər NƏ EDƏ BİLMƏLİdirlər (Do)

| Bacarıq | Performans Təsviri | DOK | Nümunə Vəzifə |
|---------|-------------------|-----|---------------|
| [Bacarıq 1] | [Konkret nə edə bilməlidirlər] | [1/2/3/4] | [Nümunə] |
| [Bacarıq 2] | [Təsvir] | [DOK] | [Nümunə] |
[...]

### Şagirdlər NECƏ DÜŞÜNMƏLİdirlər (Think)

| Thinking Skill | Təsvir | Nümunə Situasiya |
|---------------|--------|-----------------|
| Məntiqi əsaslandırma | [Necə] | [Nümunə] |
| Problem həll etmə | [Necə] | [Nümunə] |
| Tənqidi təhlil | [Necə] | [Nümunə] |
| Yaradıcı düşüncə | [Necə] | [Nümunə] |
| Metakognitiv refleksiya | [Necə] | [Nümunə] |

### Şagirdlər NECƏ DAVRANMALIDIRLƏR (Be)

| Münasibət/Dəyər | Gözlənilən Davranış | Necə Qiymətləndirilir |
|----------------|-------------------|---------------------|
| Maraq | [Davranış] | [Qiymətləndirmə] |
| Təkid | [Davranış] | [Qiymətləndirmə] |
| Əməkdaşlıq | [Davranış] | [Qiymətləndirmə] |
| Etik davranış | [Davranış] | [Qiymətləndirmə] |
[...]

## 3.3. Səriştə Səviyyələri (Proficiency Levels)

### Performans Rubrikası

| Meyar | Başlanğıc (1) | İnkişaf edir (2) | Səriştəli (3) | Qabaqcıl (4) |
|-------|--------------|----------------|--------------|-------------|
| [Meyar 1: Bilgi] | [Minimal bilgi] | [Əsas biliklər] | [Tam biliklər] | [Dərin və genişləndirilmiş biliklər] |
| [Meyar 2: Tətbiq] | [Sadə tətbiq] | [Standart situasiyalarda] | [Müxtəlif situasiyalarda] | [Yeni situasiyalarda yaradıcı tətbiq] |
| [Meyar 3: Məntiqi əsaslandırma] | [Minimal] | [Əsas səviyyədə] | [Aydın və dəqiq] | [Mürəkkəb və çoxcəhətli] |
| [Meyar 4: Kommunikasiya] | [Əsas ifadə] | [Aydın ifadə] | [Effektiv kommunikasiya] | [Səriştəli və yaradıcı kommunikasiya] |
[Əlavə meyarlar]

### PISA/TIMSS Uyğunluğu

[Bu səviyyələrin beynəlxalq standartlarla uyğunluğu]

---

# BÖLMƏ 4: QİYMƏTLƏNDİRMƏ STANDARTLARI

## 4.1. Qiymətləndirmə Fəlsəfəsi

**Principles:**
- Assessment FOR Learning (Formativ)
- Assessment OF Learning (Summativ)
- Assessment AS Learning (Metakognitiv)

**Balanced Assessment:**
- Müxtəlif növlü qiymətləndirmələr
- Validity və Reliability
- Fairness və Transparency
- Actionable feedback

## 4.2. Formativ Qiymətləndirmə (Davamlı)

### Gündəlik/Həftəlik Metodlar

| Metod | Məqsəd | Tezlik | Alət/Texnika |
|-------|--------|--------|--------------|
| Exit Tickets | [Günün öyrənməsini yoxla] | Hər dərs | [Şablon] |
| Think-Pair-Share | [Anlama səviyyəsi] | Tez-tez | [Protokol] |
| Quick Quizzes | [Əsas biliklər] | Həftəlik | [Nümunə suallar] |
| Observations | [Bacarıq və münasibətlər] | Davamlı | [Checklist] |
| Self-assessment | [Metakognitiv] | Həftəlik | [Refleksiya sualları] |
| Peer assessment | [Əməkdaşlıq və feedback] | 2 həftədə bir | [Rubrika] |
[...]

### Feedback Protokolu

**Effektiv Geri Bildirmə:**
- Timely (Vaxtında - 24-48 saat ərzində)
- Specific (Dəqiq - ümumi deyil)
- Actionable (Tətbiq edilə bilən - nə etmək lazımdır)
- Kind (Mehriban - dəstəkləyici)

**Nümunə Geri Bildirmə:**
[Yaxşı və zəif geri bildirmə nümunələri]

## 4.3. Summativ Qiymətləndirmə (Yekun)

### Vahid/Fəsil Sonu Qiymətləndirmələri

| Vahid | Qiymətləndirmə Növü | Format | Çəki | Müddət | Əhatə |
|-------|---------------------|--------|------|--------|-------|
| 1 | [Test] | [Yazılı] | X% | Y dəq | [Mövzular] |
| 2 | [Layihə] | [Performans] | X% | Z gün | [Məqsədlər] |
[...]

### İl Sonu Qiymətləndirməsi

**Format:**
[Comprehensive assessment formatı]

**Components:**
- Yazılı test: X%
- Performance task: Y%
- Portfolio: Z%

**Rubrika:**
[Detailed rubrika]

## 4.4. Performans Vəzifələri (Performance Tasks)

### Nümunə Performans Vəzifəsi 1

**Başlıq:** [Ad]
**Kontekst:** [Real dünya situasiyası]
**Vəzifə:** [Şagird nə etməlidir]
**Məhsul:** [Nə yaradılmalıdır]
**Səriştə Kriteriləri:** [Rubrika]
**Diferensiasiya:** [Müxtəlif səviyyələr üçün]
**Zaman:** [X saat/gün]

[3-5 nümunə performans vəzifəsi]

## 4.5. Portfolio Qiymətləndirməsi

**Portfolio Strukturu:**
- Required pieces (Mütləq işlər)
- Student-selected pieces (Seçilmiş işlər)
- Reflection pieces (Refleksiya)

**Qiymətləndirmə:**
- Portfolio rubrikası
- Growth evidence (İnkişaf sübutu)
- Self-assessment component

---

# BÖLMƏ 5: TƏDRİS STRATEGİYALARI VƏ PEDAQOJİ YANAŞMALAR

## 5.1. Tövsiyə olunan Pedaqoji Yanaşmalar

### Inquiry-Based Learning (Tədqiqat əsaslı)

**Necə tətbiq edilir:**
[Konkret addımlar və nümunələr]

**Fənn kontekstində:**
[Bu fənndə necə görünür]

**Nümunə Dərs:**
[Qısa dərs planı]

### Project-Based Learning (Layihə əsaslı)

**Necə tətbiq edilir:**
[Addımlar]

**Nümunə Layihə:**
[Təsvir]

[Digər pedaqoji yanaşmalar: Problem-based, Collaborative, Experiential, Blended, Flipped classroom və s.]

## 5.2. Differensiyalaşdırma Strategiyaları

### Content Differentiation

| Səviyyə | Content Variation | Nümunə |
|---------|------------------|--------|
| Qabaqcıl | [Daha mürəkkəb/dərin] | [Nümunə] |
| Orta | [Standart] | [Nümunə] |
| Dəstək lazım | [Sadələşdirilmiş/scaffolded] | [Nümunə] |

### Process Differentiation
[Müxtəlif öyrənmə yolları]

### Product Differentiation
[Müxtəlif nümayiş formaları]

### Learning Environment Differentiation
[Fiziki və psixoloji mühit]

## 5.3. Universal Design for Learning (UDL)

### Multiple Means of Representation

**Vizual:**
- [Nümunələr]

**Auditory:**
- [Nümunələr]

**Kinesthetic/Tactile:**
- [Nümunələr]

### Multiple Means of Action & Expression

**Options:**
- [Müxtəlif ifadə yolları]

### Multiple Means of Engagement

**Strategies:**
- [Maraq və motivasiya üçün]

## 5.4. Texnologiya və Süni İntellekt İnteqrasiyası

### Digital Alətlər

| Alət/Platform | Məqsəd | Necə İstifadə | Tezlik |
|--------------|--------|--------------|--------|
| [Alət 1] | [Məqsəd] | [İstifadə yolu] | [Həftəlik/Aylıq] |
| [AI Tool 1] | [AI funksiyası] | [Tətbiq] | [Tezlik] |
[...]

### Süni İntellekt Tətbiqləri (Ətraflı)

#### 1. Personalized Learning (Fərdiləşdirilmiş Öyrənmə)

**AI Platformaları:**
- [Platform adları və xüsusiyyətləri]

**Necə işləyir:**
- Adaptiv məzmun təqdimi
- Fərdi öyrənmə yolları
- Real-vaxt səviyyə uyğunlaşdırması

**Praktik Tətbiq:**
[Konkret nümunələr bu fənndə]

#### 2. Intelligent Tutoring Systems

**Xüsusiyyətlər:**
- 24/7 mövcudluq
- Fərdi feedback
- Patience və repetition

**Tətbiq:**
[Necə və nə vaxt]

#### 3. Automated Assessment və Feedback

**AI Qiymətləndirmə:**
- Auto-grading systems
- Plagiarism detection
- Writing feedback (grammar, structure)
- Real-time formative assessment

**İstifadə:**
[Praktik qeydlər]

#### 4. Virtual Laboratories və Simulations

**AI-powered Labs:**
- Virtual experiments
- Safe practice environment
- Cost-effective

**Nümunələr:**
[Konkret virtual lablar bu fənn üçün]

#### 5. Chatbots və Virtual Assistants

**Funksiyalar:**
- 7/24 sual cavablama
- Resource recommendations
- Study planning assistance

**Tətbiq:**
[Necə daxil edilir]

#### 6. Predictive Analytics

**Məqsəd:**
- At-risk şagirdləri müəyyənləşdirmə
- İntervention planning
- Performance prediction

**Etik Mülahizələr:**
- Privacy
- Bias
- Transparency

#### 7. Content Generation

**AI-generated Materials:**
- Practice problems
- Quizzes
- Study guides
- Differentiated materials

**Nəzarət:**
[Müəllim nəzarəti və qiymətləndirmə]

### Computational Thinking

**Elementlər:**
- Decomposition
- Pattern Recognition
- Abstraction
- Algorithms

**Bu fənndə:**
[Konkret tətbiq nümunələri]

---

# BÖLMƏ 6: İNKLYUZİVLİK VƏ XÜSULSI EHTİYACLAR

## 6.1. Universal Access

### English Language Learners (ELL)

**Strategies:**
- Simplified language
- Visual supports
- Bilingual resources
- Extra time

**Konkret Tətbiq:**
[Nümunələr]

### Students with Disabilities

**Accommodations:**
- Physical accommodations
- Assistive technology
- Modified materials
- Extended time

**IEP Considerations:**
[Qeydlər]

### Gifted and Talented

**Enrichment:**
- Advanced content
- Independent projects
- Mentorship opportunities
- Acceleration options

**Nümunələr:**
[Konkret genişləndirmə fəaliyyətləri]

### Socio-economically Disadvantaged

**Support:**
- Free resources
- Community programs
- Technology access
- Extra support sessions

---

# BÖLMƏ 7: RESURLAR VƏ MATERİALLAR

## 7.1. Əsas Təlim Materialları

### Dərsliklər
**Əsas Dərslik:**
- Adı: [Ad]
- Müəllif: [Müəllif]
- Nəşriyyat: [Nəşriyyat]
- ISBN: [ISBN]
- Səviyyə: [Uyğunluq]

**Əlavə Dərsliklər:**
[Siyahı]

### Workbooks və Practice Materials
[Siyahı]

## 7.2. Digital Resurslar

### Onlayn Platformalar

| Platform | Məqsəd | Link | Qeyd |
|----------|--------|------|------|
| [Platform 1] | [Məqsəd] | [URL] | [İstifadə qeydi] |
[...]

### Apps və Software
[Siyahı]

### Virtual Resources
- Virtual labs
- Simulations
- Interactive demos

## 7.3. Fiziki Materiallar və Manipulativlər

### Required Materials
[Mütləq lazım olan materiallar]

### Recommended Materials
[Tövsiyə olunan əlavə materiallar]

## 7.4. Müəllim Resursları

### Professional Development
- Recommended courses
- Workshops
- Webinars
- Books və articles

### Lesson Plans və Teaching Guides
[Hazır dərs planları və təlimatlar]

### Assessment Tools
- Test banks
- Rubrics
- Checklists

---

# BÖLMƏ 8: REAL DÜNYA ƏLAQƏLƏRİ

## 8.1. Karyera Əlaqələri

### Bu Fənnlə Əlaqəli Karyeralar

| Karyera | Fənnin Rolu | Lazım Olan Bacarıqlar |
|---------|------------|---------------------|
| [Karyera 1] | [Necə istifadə olunur] | [Əlaqəli bacarıqlar] |
[...]

### Guest Speakers və Field Trips
[İmkanlar]

## 8.2. Real Həyat Tətbiqləri

### Gündəlik Həyatda

| Situasiya | Fənnin Tətbiqi | Əhəmiyyət |
|-----------|---------------|-----------|
| [Situasiya 1] | [Necə işlədilir] | [Niyə vacibdir] |
[...]

### Cəmiyyət Problemləri
[Fənnin cəmiyyət problemlərinin həllində rolu]

## 8.3. Fənlərarası Əlaqələr (Cross-Curricular)

### Digər Fənlərlə İnteqrasiya

| Fənn | Ümumi Mövzular/Konseptlər | İnteqrasiya İdeyaları |
|------|--------------------------|---------------------|
| [Fənn 1] | [Ümumi məzmun] | [Birgə layihə ideya] |
[...]

### Thematic Units
[Fənlərarası tematik vahidlər]

---

# BÖLMƏ 9: AZƏRBAYCAN KONTEKSTİ VƏ MİLLİ DƏYƏRLƏRİ

## 9.1. Milli Mənəvi Dəyərlərin İnteqrasiyası

### Azərbaycan Tarixi və Mədəniyyəti

**Necə Daxil Edilir:**
- Yerli nümunələr və kontekst
- Milli qəhrəmanlar və almlər
- Azərbaycan tədqiqatçılarının töhfələri
- Yerli mədəniyyət və ənənələr

**Konkret Nümunələr:**
[Bu fənndə Azərbaycan konteksti]

### Dil və Terminologiya

**Azərbaycan Dilində Terminlər:**
| Termin (AZ) | İngilis | İzah |
|------------|---------|------|
| [Term] | [English] | [Explanation] |

### Yerli Resurslar və İmkanlar

**Azərbaycanda:**
- Müəssisələr və təşkilatlar
- Muzeylar və elm mərkəzləri
- Universitetlər və tədqiqat institutları

## 9.2. Qlobal Perspektiv və Mədəni Həssaslıq

### Qlobal Vətəndaşlıq

**Necə İnkişaf Etdirilir:**
- Beynəlxalq nümunələr
- Qlobal problemlərə baxış
- Mədəniyyətlərarası anlayış
- Davamlı inkişaf

### Mədəni Müxtəliflik

**Respektli Yanaşma:**
- Müxtəlif perspektivlər
- İnkluziv nümunələr
- Stereotiplərdən qaçınmaq

---

# BÖLMƏ 10: DAVAМLI TƏKMİLLƏŞDİRMƏ

## 10.1. Monitorinq və Qiymətləndirmə

### Standartın Təsirinin Ölçülməsi

**İndikatorlar:**
- Şagird performansı (test nəticələri, portfolios)
- Şagird cəlb edilməsi (maraq, iştirak)
- Müəllim feedback
- Valideyn rəyləri

**Məlumat Toplama:**
[Metodlar və tezlik]

### Davamlı İyileşdirmə Dövrü

**Plan-Do-Check-Act:**
1. Plan: Təkmilləşdirmə sahələrini müəyyənləşdirmək
2. Do: Dəyişiklikləri həyata keçirmək
3. Check: Təsiri ölçmək
4. Act: Uyğunlaşdırmaq və genişləndirmək

## 10.2. Yenilənmə Qrafiki

**Regular Review:**
- İllik: Minor updates (kiçik yenilənmələr)
- 3 il: Moderate revision (orta səviyyə təftişi)
- 5 il: Major overhaul (əsas yenidən baxış)

**Trigger Events:**
- Beynəlxalq standartlarda dəyişikliklər
- Əhəmiyyətli texnoloji irəliləyişlər
- Tədris tədqiqatlarından yeni sübutlar
- Cəmiyyət ehtiyaclarında dəyişikliklər

---

# ƏLAVƏLƏzər

## A. Terminologiya Lüğəti

| Termin (AZ) | İngilis | Təsvir |
|------------|---------|--------|
| [Termin] | [English term] | [Detailed explanation] |
[...]

## B. Əlavə Oxu Materialları

### Müəllimlər üçün
1. [Mövzu]: [Məqalə/Kitab/Resurs] - [Qısa izah]
2. [...]

### Şagirdlər üçün
1. [Mövzu]: [Resurs] - [Səviyyə və izah]
2. [...]

### Valideynlər üçün
1. [Mövzu]: [Resurs] - [Necə dəstək göstərmək]
2. [...]

## C. Alignment Cədvəlləri

### PISA ilə Uyğunlama

| Bu Standartın Komponenti | PISA Framework Komponenti | Uyğunluq |
|--------------------------|--------------------------|----------|
| [Komponent] | [PISA element] | [Explanation] |
[...]

### TIMSS ilə Uyğunlama
[Oxşar cədvəl]

### OECD Learning Compass 2030
[Oxşar cədvəl]

## D. Yoxlama Siyahıları

### Dərslik Müəllifləri üçün Checklist

- [ ] Standartda göstərilən bütün məzmun sahələri əhatə edilib
- [ ] Bilgi dərinliyi (DOK) uyğun təqdim edilib
- [ ] Proqressiya və ardıcıllıq düzgündür
- [ ] Nümunələr müxtəlif və əhatəlidir
- [ ] Tapşırıqlar Bloom səviyyələrini əks etdirir
- [ ] Diferensiasiya imkanları var
- [ ] Real həyat əlaqələri daxil edilib
- [ ] Qiymətləndirmə resursları var
- [ ] Vizual və interaktiv elementlər var
- [ ] Texnologiya inteqrasiyası düşünülüb
[...]

### Kurrikulum Yazıçıları üçün Checklist
[...]

### Müəllimlər üçün Checklist
[...]

## E. Nümunə Dərs Planları

### Nümunə Dərs Planı 1

**Mövzu:** [Mövzu]
**Məqsəd:** [Məqsəd]
**Müddət:** [Dəqiqə/Saat]
**Materiallar:** [Siyahı]

**Dərs Strukturu:**
1. Engage ([X] dəq): [Fəaliyyət]
2. Explore ([X] dəq): [Fəaliyyət]
3. Explain ([X] dəq): [Fəaliyyət]
4. Elaborate ([X] dəq): [Fəaliyyət]
5. Evaluate ([X] dəq): [Qiymətləndirmə]

**Diferensiasiya:**
- Qabaqcıl: [Strategiya]
- Dəstək: [Strategiya]

**Qiymətləndirmə:**
- Formativ: [Metod]
- Summativ: [Metod]

[3-5 nümunə dərs planı müxtəlif mövzular üzrə]

## F. Assessment Bank

### Nümunə Suallar (Bloom Səviyyəsinə görə)

**Remember:**
1. [Sual]

**Understand:**
1. [Sual]

**Apply:**
1. [Sual]

**Analyze:**
1. [Sual]

**Evaluate:**
1. [Sual]

**Create:**
1. [Sual]

### Nümunə Performans Vəzifələri
[Ətraflı nümunələr]

## G. Rubrikalar

### Ümumi Rubrika - Problemlərin Həlli

| Kriteriya | Başlanğıc (1) | İnkişaf (2) | Səriştəli (3) | Qabaqcıl (4) |
|-----------|--------------|-----------|--------------|-------------|
| Problemin anlaşılması | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |
| Strategiya seçimi | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |
| İcra | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |
| Məntiqi əsaslandırma | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |
| Kommunikasiya | [Təsvir] | [Təsvir] | [Təsvir] | [Təsvir] |

[Müxtəlif bacarıqlar üçün rubrikalar]

## H. Parent Communication Templates

### İllik Məktub Şablonu
[Valideynlərə göndəriləcək məktub - ildə nə öyrəniləcək]

### Monthly Update Template
[Aylıq update şablonu]

### Individual Progress Report
[Fərdi progress hesabatı şablonu]

---

**STANDART VERSİYASI**: 1.0  
**HAZIRLANMA TARİXİ**: [Tarix]  
**NÖVBƏTI YENİLƏNMƏ**: [Tarix + 1 il]  
**HAZIRLAYANLAR**: [Komanda]  
**ƏLAQƏ**: standards@arti.edu.az

---

**METADAÇıxarılması və İNDEKSLƏŞDİRMƏ**

Açar sözlər: [Keywords]
Fənn: [Subject]
Sinif: [Grade]
Beynəlxalq Uyğunluq: PISA, TIMSS, OECD
Pedaqoji Yanaşma: [Approaches]
Texnologiya: AI, Digital Tools
```

## VACB SON QEYDLƏR

**DƏRSLIK MÜƏLLİFİ ÜÇÜN:**
Bu standart sizə NƏ, NECƏ və NİYƏ-ni verir. Hər mövzu, hər bacarıq, hər konsept AÇIQ şəkildə izah edilib. Proqressiya və dərinlik göstərilib. Nümunələr və qiymətləndirmə metodları var.

**KURRİKULUM YAZÇISI ÜÇÜN:**
Bütün öyrənmə məqsədləri SMART formatdadır və Bloom/DOK səviyyələri ilə əlaqələndirilmişdir. Zaman təxminləri, qiymətləndirmə strategiyaları, resurlar hamısı daxildir.

**MÜƏLLIM ÜÇÜN:**
Nə öyrətməli, niyə öyrətməli, necə öyrətməli, necə qiymətləndirməli - hamısı aydın və praktikdir.

**BEYNƏLXALQ SƏVIYYƏ:**
PISA, TIMSS, OECD, UNESCO, P21, UDL, Bloom, Webb DOK - bütün qlobal çərçivələr inteqrasiya edilib.

**SÜNİ İNTELLEKT:**
AI tətbiqləri geniş və praktik şəkildə əks etdirilib - personalized learning-dən tutmuş automated assessment-ə qədər.

**21-Cİ ƏSR:**
4C-lər, digital literacy, computational thinking, global citizenship - hamısı daxildir.

**AZƏRBAYCAN:**
Milli dəyərlər, yerli kontekst, Azərbaycan nümunələri qorunub.

İndi yarat - ƏHATƏLI, ƏTRAFSLI, İSTİFADƏYƏ HAZIР!
",
  subject$name_az, grade$level_az,
  GLOBAL_EDUCATION_FRAMEWORK,
  STANDARD_STRUCTURE_FRAMEWORK,
  standards_text,
  subject$name_az, grade$level_az)
  
  # Claude ilə yarat
  claude_result <- call_claude_api(
    prompt = claude_prompt,
    system_prompt = "Sən beynəlxalq səviyyəli təhsil standartları ekspertisən. OECD, UNESCO, PISA, TIMSS kimi qlobal çərçivələri dərindən bilirsən. Standartları həm akademik cəhətdən sərt, həm də praktiki olaraq tətbiq edilə bilən formada hazırlayırsan.",
    max_tokens = 16000,
    temperature = 1.0
  )
  
  if (is.null(claude_result)) {
    cat("❌ Claude ilə yaradılmadı!\n")
    return(NULL)
  }
  
  # GPT ilə təkmilləşdirmə (opsional)
  cat("\n🤖 ADDIM 3: GPT-4o ilə təkmilləşdirmə və yoxlama...\n\n")
  
  gpt_prompt <- sprintf("
Aşağıda Azərbaycan üçün hazırlanmış %s fənni, %s üçün təhsil standartı verilmişdir.

Sənin vəzifən bu standartı YOXLAYIB aşağıdakı aspektlərdən TƏKMİLLƏŞDİRMƏK və ƏLAVƏLƏR TƏKLİF ETMƏKdir:

1. **Süni İntellekt Tətbiqlərini** daha da GENİŞLƏNDİRMƏK
2. **21-ci əsr bacarıqlarını** daha KONKRET və ÖLÇÜLƏBİLƏN etmək
3. **Dərslik yazıçıları üçün** daha AYDIN və İSTİFADƏYƏ HAZIR strukturlar təklif etmək
4. **Qiymətləndirmə metodlarını** daha MÜXTƏLİFLƏŞDİRMƏK
5. **Real dünya əlaqələrini** GÜCLƏNDİRMƏK

## Mövcud Standart:

%s

## Sənin Əlavələrin və Təkmilləşdirmə Təkliflərin:

YALNIZ ƏSAS və DƏYƏRLİ TƏKMİLLƏŞDİRMƏ TƏKLİFLƏRİNİ VER.

Format:

**ƏLAVƏ VƏ TƏKMİLLƏŞDİRMƏ TƏKLİFLƏRİ**

### 1. Süni İntellekt - Əlavə Tətbiqlər

[Konkret AI alətləri və onların dərs prosesində necə istifadə ediləcəyi]

### 2. 21-ci Əsr Bacarıqları - Ölçülə bilən göstəricilər

[Hər bacarıq üçün konkret performans indikatorları və rubrikalar]

### 3. Dərslik Yazıçıları üçün - Əlavə Təlimatlar

[Konkret bölmələr, nümunələr, tapşırıq növləri haqqında əlavə məlumat]

### 4. Qiymətləndirmə - Yeni Metodlar

[İnnovativ qiymətləndirmə yanaşmaları və alətləri]

### 5. Real Dünya - Praktik Əlaqələr

[Konkret real həyat layihələri və karyera əlaqələri]

### 6. Azərbaycan Konteksti - Milli Resurslar

[Azərbaycana xas əlavə nümunələr və resurslar]
",
  subject$name_az, grade$level_az,
  claude_result)
  
  gpt_result <- call_gpt_api(
    prompt = gpt_prompt,
    system_prompt = "Sən təhsil texnologiyaları, innovativ pedaqogika və qlobal təhsil trendləri üzrə ekspertsen. AI, STEM, 21st century skills və real-world applications sahələrində dərin biliyinə sahivsən.",
    max_tokens = 8000
  )
  
  # Nəticələri birləşdir
  final_result <- claude_result
  
  if (!is.null(gpt_result)) {
    final_result <- paste0(
      final_result,
      "\n\n",
      "═══════════════════════════════════════════════════════════════\n",
      "# ƏLAVƏ TƏKMİLLƏŞDİRMƏLƏR VƏ GENİŞLƏNDİRMƏLƏR\n",
      "## (GPT-4o tərəfindən təklif edilən əlavələr)\n",
      "═══════════════════════════════════════════════════════════════\n\n",
      gpt_result
    )
    cat("✅ GPT-4o təkmilləşdirmələri əlavə edildi\n\n")
  }
  
  # Faylda saxla
  output_dir <- "~/Desktop/Tam_laihe_SI/02_Standartlar"
  output_dir <- path.expand(output_dir)
  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  filename <- sprintf("Advanced_Standard_%s_%dsinif_%s.md", 
                     subject_code, grade_num, timestamp)
  filepath <- file.path(output_dir, filename)
  
  writeLines(final_result, filepath, useBytes = TRUE)
  cat("💾 Fayl saxlanıldı:", filename, "\n\n")
  
  # Bazaya yaz
  cat("💾 Bazaya yazılır...\n")
  
  country_id <- dbGetQuery(con, "SELECT id FROM countries WHERE code = 'AZ'")$id[1]
  subject_id <- dbGetQuery(con, "SELECT id FROM subjects WHERE code = $1", 
                          params = list(subject_code))$id[1]
  grade_id <- dbGetQuery(con, "SELECT id FROM grades WHERE grade_number = $1", 
                        params = list(grade_num))$id[1]
  
  query <- "
    INSERT INTO standards (country_id, subject_id, grade_id, standard_text,
                          document_source, is_ai_generated, generation_model)
    VALUES ($1, $2, $3, $4, $5, TRUE, 'claude-sonnet-4-5 + gpt-4o')
    ON CONFLICT (country_id, subject_id, grade_id) 
    DO UPDATE SET 
      standard_text = EXCLUDED.standard_text,
      document_source = EXCLUDED.document_source,
      is_ai_generated = TRUE,
      generation_model = 'claude-sonnet-4-5 + gpt-4o',
      updated_at = CURRENT_TIMESTAMP
    RETURNING id
  "
  
  db_result <- dbGetQuery(con, query, params = list(
    country_id, subject_id, grade_id, final_result, filename
  ))
  
  cat("✅ Bazaya yazıldı. ID:", db_result$id, "\n\n")
  
  return(list(
    text = final_result,
    file_path = filepath,
    db_id = db_result$id
  ))
}

# ═════════════════════════════════════════════════════
# Əsas funksiya
# ═════════════════════════════════════════════════════

main <- function() {
  cat("\n")
  cat("╔════════════════════════════════════════════════════════════╗\n")
  cat("║   QABAQCIL MULTİ-AI STANDART YARATMA SİSTEMİ              ║\n")
  cat("║   Claude Sonnet 4.5 + GPT-4o                              ║\n")
  cat("║   Beynəlxalq Çərçivələr + Qlobal Təhsil Prinsipləri      ║\n")
  cat("╚════════════════════════════════════════════════════════════╝\n")
  
  con <- connect_db()
  if (is.null(con)) {
    cat("❌ Baza əlaqəsi qurulmadı!\n")
    return(FALSE)
  }
  
  result <- generate_standard_multi_ai(
    con = con,
    subject_code = "MATH",
    grade_num = 1,
    country_codes = c("FI", "SG", "EE", "JP", "CA", "KR", "GB")
  )
  
  disconnect_db(con)
  
  if (!is.null(result)) {
    cat("\n")
    cat("╔════════════════════════════════════════════════════════════╗\n")
    cat("║   ✅ UĞURLU - QABAQCIL STANDART YARADILDI                 ║\n")
    cat("╚════════════════════════════════════════════════════════════╝\n\n")
    cat("Fayl:", result$file_path, "\n")
    cat("Ölçü:", round(file.size(result$file_path)/1024, 1), "KB\n")
    cat("Baza ID:", result$db_id, "\n\n")
    return(TRUE)
  } else {
    cat("\n❌ Standart yaradılmadı!\n\n")
    return(FALSE)
  }
}

# İcra et
if (!interactive()) {
  main()
}
