# ActionMap


## Basic Info

Heroku Deployment: [https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com](https://actionmap-infinitelooplegends-f13c56ba3bab.herokuapp.com)

---

ActionMap is an app that allows users to learn more about their representatives,
political events in their area as well as aggregate, share and view news items in their locality.

---

## Tech Stack
- Ruby on Rails (MVC)
- HAML views, SCSS styling, and vanilla JavaScript
- ActiveRecord with SQLite in development (production-ready for Postgres)
- Webpack/JS bundling and Rails asset pipeline
- External APIs for civic data and news aggregation
- RSpec and Cucumber for testing

## Lessons Learned
- Building a full-stack Rails app end-to-end (routes, controllers, models, views)
- Integrating external data sources and handling API failures gracefully
- Designing user workflows for search, filtering, and map-based exploration
- Writing automated tests to prevent regressions while iterating quickly
- Collaborating in a shared repo with iterative development and reviews

## Testing
- RSpec covers models, helpers, controllers, and request specs
- Cucumber features exercise end-to-end user flows

## Pitfalls and Challenges
- API rate limits and intermittent failures required defensive handling and caching
- Data inconsistencies across sources (naming, missing fields, or stale entries)
- Frontend state complexity around maps, filters, and search interactions
- Keeping test data realistic while still keeping the test suite fast

## Why This Matters
ActionMap demonstrates real-world web development skills—API integration,
data modeling, UI/UX decisions, and automated testing—while addressing a civic
need: making local political information more accessible and actionable.

