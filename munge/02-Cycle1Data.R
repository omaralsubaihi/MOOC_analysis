# percentage of drop outs 
attrition_data <- all_enrolments %>%
  # calculate successes and dropouts
  summarise(
    Success = sum(is_successful == 1),
    Dropout = sum(is_successful == 0)
  ) %>%
  # map success and dropout to their counts
  pivot_longer(cols = everything(), names_to = "Status", values_to = "Count") %>%
  mutate(
    # calculate percentage
    Percentage = Count / sum(Count) * 100,
    label = paste0(Status, "\n", round(Percentage, 1), "%")
  )


# calculate number of learners per iteration
learner_summary <- all_enrolments %>%
  filter(tolower(role) == "learner") %>%
  group_by(iteration) %>%
  summarise(Learners = n_distinct(learner_id)) %>%
  arrange(iteration) %>%
  mutate(iteration = paste("Run", iteration))
# total count
learner_total_row <- data.frame(
  iteration = "Total", 
  Learners = sum(learner_summary$Learners)
)

# filter the questions summary for learners only
valid_learner_list <- all_enrolments %>%
  filter(tolower(role) == "learner") %>%
  select(learner_id, iteration)

# Count responses per iteration for valid learners
question_summary <- all_questions %>%
  inner_join(valid_learner_list, by = c("learner_id", "iteration")) %>%
  group_by(iteration) %>%
  summarise(Responses = n()) %>%
  arrange(iteration) %>%
  mutate(iteration = paste("Run", iteration))

# total count
question_total_row <- data.frame(
  iteration = "Total", 
  Responses = sum(question_summary$Responses)
)

# merge tables with total count
final_learner_table <- bind_rows(learner_summary, learner_total_row)
final_question_table <- bind_rows(question_summary, question_total_row)

# Data used in Cycle 1
cycle1_data <- learner_performance %>%
  # select only week 1 results
  select(learner_id, iteration, is_successful, week_1) %>%
  # Remove NAs
  filter(!is.na(week_1))

# cache variables
cache('attrition_data')
cache('final_learner_table')
cache('final_question_table')
cache('cycle1_data')
