library(httr)
library(jsonlite)

get_claude_api_key <- function() {
  env_path <- path.expand("~/Desktop/Tam_laihe_SI/.env")
  if (!file.exists(env_path)) stop("❌ .env yoxdur!")
  
  env_content <- readLines(env_path, warn = FALSE)
  api_key_line <- grep("^ANTHROPIC_API_KEY=", env_content, value = TRUE)
  if (length(api_key_line) == 0) stop("❌ Key yoxdur!")
  
  api_key <- sub("^ANTHROPIC_API_KEY=", "", api_key_line[1])
  api_key <- gsub("\"", "", api_key)
  trimws(api_key)
}

call_claude_api <- function(prompt, 
                            system_prompt = "You are a helpful assistant.",
                            model = "claude-sonnet-4-20250514",
                            max_tokens = 16000,
                            temperature = 0.7) {
  
  cat("🤖 Claude API sorğusu...\n")
  cat("   Model:", model, "\n")
  cat("   Max tokens:", max_tokens, "\n\n")
  
  api_key <- get_claude_api_key()
  
  body_list <- list(
    model = model,
    max_tokens = as.integer(max_tokens),
    temperature = temperature,
    messages = list(
      list(role = "user", content = prompt)
    )
  )
  
  if (!is.null(system_prompt) && nchar(system_prompt) > 0) {
    body_list$system <- system_prompt
  }
  
  body_json <- toJSON(body_list, auto_unbox = TRUE, pretty = FALSE)
  
  cat("📦 Request göndərilir...\n")
  
  response <- POST(
    url = "https://api.anthropic.com/v1/messages",
    add_headers(
      "x-api-key" = api_key,
      "anthropic-version" = "2023-06-01",
      "content-type" = "application/json"
    ),
    body = body_json,
    encode = "raw",
    timeout(300)
  )
  
  status <- status_code(response)
  cat("📡 Status:", status, "\n\n")
  
  if (status != 200) {
    cat("❌ API Xətası!\n")
    cat(content(response, "text", encoding = "UTF-8"), "\n\n")
    return(NULL)
  }
  
  # Parse - DÜZƏLDİLMİŞ
  result_text <- content(response, "text", encoding = "UTF-8")
  result_json <- fromJSON(result_text, simplifyVector = FALSE)
  
  # content array-dan text çıxar
  if (!is.null(result_json$content) && length(result_json$content) > 0) {
    text_content <- result_json$content[[1]]$text
    cat("✅ Cavab alındı:", nchar(text_content), "simvol\n\n")
    return(text_content)
  }
  
  cat("❌ Cavabda text yoxdur!\n")
  return(NULL)
}

get_openai_api_key <- function() {
  env_path <- path.expand("~/Desktop/Tam_laihe_SI/.env")
  if (!file.exists(env_path)) return(NULL)
  
  env_content <- readLines(env_path, warn = FALSE)
  api_key_line <- grep("^OPENAI_API_KEY=", env_content, value = TRUE)
  if (length(api_key_line) == 0) return(NULL)
  
  api_key <- sub("^OPENAI_API_KEY=", "", api_key_line[1])
  api_key <- gsub("\"", "", api_key)
  trimws(api_key)
}

call_gpt_api <- function(prompt, system_prompt = "", model = "gpt-4o",
                        max_tokens = 4000, temperature = 0.7) {
  
  api_key <- get_openai_api_key()
  if (is.null(api_key)) return(NULL)
  
  body <- list(
    model = model,
    messages = list(
      list(role = "system", content = system_prompt),
      list(role = "user", content = prompt)
    ),
    max_tokens = max_tokens,
    temperature = temperature
  )
  
  response <- POST(
    url = "https://api.openai.com/v1/chat/completions",
    add_headers(
      "Authorization" = paste("Bearer", api_key),
      "Content-Type" = "application/json"
    ),
    body = toJSON(body, auto_unbox = TRUE),
    encode = "json"
  )
  
  if (status_code(response) == 200) {
    result <- content(response, "parsed")
    return(result$choices[[1]]$message$content)
  }
  
  return(NULL)
}
