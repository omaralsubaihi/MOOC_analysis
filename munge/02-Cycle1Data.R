# 1. Calculate Learner counts per iteration
learner_summary <- all_enrolments %>%
  filter(tolower(role) == "learner") %>%
  group_by(iteration) %>%
  summarise(Learners = n_distinct(learner_id)) %>%
  arrange(iteration) %>%
  mutate(iteration = paste("Run", iteration))
# 2. Add the Total row
learner_total_row <- data.frame(
  iteration = "Total", 
  Learners = sum(learner_summary$Learners)
)

# 1. Identify valid learner IDs to filter the questions
valid_learner_list <- all_enrolments %>%
  filter(tolower(role) == "learner") %>%
  select(learner_id, iteration)

# 2. Count responses per iteration for valid learners
question_summary <- all_questions %>%
  inner_join(valid_learner_list, by = c("learner_id", "iteration")) %>%
  group_by(iteration) %>%
  summarise(Responses = n()) %>%
  arrange(iteration) %>%
  mutate(iteration = paste("Run", iteration))

# 3. Add the Total row
question_total_row <- data.frame(
  iteration = "Total", 
  Responses = sum(question_summary$Responses)
)

final_question_table <- bind_rows(question_summary, question_total_row)
final_learner_table <- bind_rows(learner_summary, learner_total_row)

# Prepare the specific data for Cycle 1 Regression
cycle1_data <- learner_performance %>%
  # We only need Week 1 for this cycle
  select(learner_id, iteration, is_successful, week_1) %>%
  # Remove learners who didn't attempt the Week 1 quiz to avoid NA errors
  filter(!is.na(week_1))

cache('cycle1_data')
