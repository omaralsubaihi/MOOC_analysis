# define file types
file_types <- c("enrolments", "step-activity", "question-response", 
                "archetype-survey-responses", "leaving-survey-responses", 
                "video-stats", "weekly-sentiment-survey-responses")

for (type in file_types) {
  # load file types in a list
  files <- list.files(path = "data", pattern = paste0("_", type, ".csv"), full.names = TRUE)
  
  # merge files from each type together
  combined_data <- files %>%
    map_df(~read_csv(.x, col_types = cols(.default = "c")) %>%
             mutate(batch = str_extract(.x, "\\d")))
  
  # standardize the file names
  obj_name <- paste0("all_", str_replace_all(type, "-", "_"))
  assign(obj_name, combined_data)
}

# clean variable types
all_enrolments <- all_enrolments %>%
  mutate(
    enrolled_at = as_datetime(enrolled_at),
    fully_participated_at = as_datetime(fully_participated_at),
    # target var, success or failure
    is_successful = ifelse(!is.na(fully_participated_at), 1, 0)
  )

# quiz scores to binary var
all_question_response <- all_question_response %>%
  mutate(correct = ifelse(correct == "true", 1, 0))

cache('all_enrolments')
cache('all_step_activity')