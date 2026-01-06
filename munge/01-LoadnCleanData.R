# --- 1. Load Enrolments ---
enrol_files <- list.files("data", pattern = "enrolments.csv", full.names = TRUE)
all_enrolments <- enrol_files %>%
  set_names() %>%
  map_df(~read_csv(.), .id = "iteration") %>%
  mutate(
    iteration = as.numeric(str_extract(basename(iteration), "\\d+")), 
    is_successful = ifelse(!is.na(fully_participated_at), 1, 0)
  ) %>%
  filter(role == "learner")

# --- 2. Load Question Responses ---
quest_files <- list.files("data", pattern = "question-response.csv", full.names = TRUE)
all_questions <- quest_files %>%
  set_names() %>%
  map_df(~read_csv(.), .id = "iteration") %>%
  mutate(
    iteration = as.numeric(str_extract(basename(iteration), "\\d+"))
  )

# --- 3. Refined Performance Prep ---
learner_performance <- all_questions %>%
  inner_join(all_enrolments %>% select(learner_id, iteration, is_successful), 
             by = c("learner_id", "iteration")) %>%
  mutate(
    correct_numeric = ifelse(tolower(correct) == "true", 1, 0)
  ) %>%
  group_by(learner_id, iteration, is_successful, week_number) %>%
  summarise(
    total_score = sum(correct_numeric, na.rm = TRUE), 
    .groups = "drop"
  ) %>%
  pivot_wider(names_from = week_number, values_from = total_score, names_prefix = "week_")

cache('learner_performance')