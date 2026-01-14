# load all enrollment files into a list
enrol_files <- list.files("data", pattern = "enrolments.csv", full.names = TRUE)

# load enrollment data files 
all_enrolments <- enrol_files %>%
  set_names() %>%
  map_df(~read_csv(.), .id = "iteration") %>%
  mutate(
    # get iteration number and store in variable
    iteration = as.numeric(str_extract(basename(iteration), "\\d+")), 
    # create success variable based on fully participated timestamp
    is_successful = ifelse(!is.na(fully_participated_at), 1, 0)
  ) %>%
  # filter for only learners
  filter(role == "learner")

# load all quiz files into a list
quest_files <- list.files("data", pattern = "question-response.csv", full.names = TRUE)

# load quiz data files
all_questions <- quest_files %>%
  set_names() %>%
  map_df(~read_csv(.), .id = "iteration") %>%
  mutate(
    # get iteration number and store in variable
    iteration = as.numeric(str_extract(basename(iteration), "\\d+"))
  )

# Filter out records where learner_id is NA or an empty string
all_questions <- all_questions %>%
  filter(!is.na(learner_id) & learner_id != "")

# merge both file types 
learner_performance <- all_questions %>%
  # filter for distinct responses to questions
  distinct(learner_id, iteration, week_number, question_number, response, .keep_all = TRUE) %>%
  inner_join(all_enrolments %>% select(learner_id, iteration, is_successful), 
             by = c("learner_id", "iteration")) %>%
  mutate(
    # transform correct to 0 for false and 1 for true
    correct_numeric = ifelse(tolower(correct) == "true", 1, 0)
  ) %>%
  group_by(learner_id, iteration, is_successful, week_number) %>%
  summarise(
    # calculate quiz score
    total_score = sum(correct_numeric, na.rm = TRUE), 
    .groups = "drop"
  ) %>% # pivot wider to create a summary for each leaner
  pivot_wider(names_from = week_number, values_from = total_score, names_prefix = "week_")

# cache variables 
cache('all_enrolments')
cache('all questions')
cache('learner_performance')