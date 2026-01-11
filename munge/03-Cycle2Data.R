# Filter for learners who have scores for both weeks to see the combined effect
cycle2_data <- learner_performance %>%
  filter(!is.na(week_1), !is.na(week_2)) %>%
  mutate(performance_delta = week_2 - week_1)

cache('cycle2_data')

