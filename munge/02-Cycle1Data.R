# first week perfomance
w1_performance <- all_question_response %>%
  filter(week_number == 1) %>%
  group_by(learner_id) %>%
  summarise(avg_score_w1 = mean(correct, na.rm = TRUE))

# left join files needed for cycle 1
cycle1_data <- all_enrolments %>%
  select(learner_id, batch, is_successful, country) %>%
  left_join(all_archetype_survey_responses %>% select(learner_id, archetype), 
            by = "learner_id") %>%
  left_join(w1_performance, by = "learner_id") %>%
  # replace missing with unknown
  mutate(
    archetype = replace_na(archetype, "Unknown"),
    avg_score_w1 = replace_na(avg_score_w1, 0)
  )

cache('cycle1_data')