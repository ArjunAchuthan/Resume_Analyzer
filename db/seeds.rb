# db/seeds.rb

puts "Clearing existing data..."
MatchReport.destroy_all
JobDescription.destroy_all
ResumeAnalysis.destroy_all
Resume.destroy_all
User.destroy_all

puts "Creating demo user..."
user = User.create!(
  name: "Demo User",
  email_address: "demo@auracv.com",
  password: "password123"
)

puts "Creating resumes and analyses..."

# Resume 1: Senior Developer (high score)
resume_sr = user.resumes.build(title: "Senior Full Stack Rails Developer")
resume_sr.file.attach(
  io: StringIO.new("JOHN DOE\nSenior Software Engineer\n\nEXPERIENCE:\n- Built scalable APIs using Ruby on Rails, PostgreSQL, and Redis.\n- Designed front-ends using React, JavaScript, and Tailwind CSS.\n- Managed containerized workloads using Docker, AWS, and Git.\n\nSKILLS:\nRuby, Ruby on Rails, React, JavaScript, HTML, CSS, TailwindCSS, PostgreSQL, Redis, Docker, Git, AWS, REST APIs"),
  filename: "john_doe_senior_rails.pdf",
  content_type: "application/pdf"
)
resume_sr.save!

resume_sr.create_resume_analysis!(
  ats_score: 88,
  summary: "Highly competitive profile with comprehensive expertise in Ruby on Rails, frontend styling with Tailwind, and database operations. Demonstrates strong infrastructure practices using Docker and AWS.",
  skills_matched: ["Ruby", "Ruby on Rails", "React", "JavaScript", "HTML", "CSS", "TailwindCSS", "PostgreSQL", "Redis", "Docker", "Git", "AWS", "REST APIs"],
  skills_missing: ["RSpec", "Kubernetes", "GraphQL", "CI/CD"],
  improvement_suggestions: [
    {
      "section" => "Experience",
      "before" => "Built scalable APIs using Ruby on Rails.",
      "after" => "Architected and deployed high-performance REST APIs using Rails 8 and PostgreSQL, optimizing database queries to reduce response latencies by 35%.",
      "reason" => "Includes quantifiable metrics and highlights active engineering ownership."
    }
  ],
  grammar_suggestions: [],
  job_role_recommendations: [
    { "role" => "Senior Rails Engineer", "score" => 94, "match_reason" => "Direct alignment with Rails MVC, database design, and caching layers." },
    { "role" => "Full Stack Developer", "score" => 88, "match_reason" => "Strong proficiency across modern backend frameworks and React." }
  ]
)

# Resume 2: Junior Developer (low score)
resume_jr = user.resumes.build(title: "Junior Frontend Developer")
resume_jr.file.attach(
  io: StringIO.new("JANE SMITH\nAspiring Developer\n\nSKILLS:\nHTML, CSS, JavaScript, Photoshop\n\nEDUCATION:\nSelf-taught programmer."),
  filename: "jane_smith_frontend.pdf",
  content_type: "application/pdf"
)
resume_jr.save!

resume_jr.create_resume_analysis!(
  ats_score: 48,
  summary: "Entry level profile showing foundational client side skills. The resume lacks modern responsive layout frameworks, backend database integration, or state management experience.",
  skills_matched: ["HTML", "CSS", "JavaScript"],
  skills_missing: ["React", "TailwindCSS", "Ruby", "Ruby on Rails", "Git", "PostgreSQL"],
  improvement_suggestions: [
    {
      "section" => "Skills",
      "before" => "HTML, CSS, JavaScript, Photoshop",
      "after" => "HTML5, CSS3, Modern JavaScript (ES6+), React.js, TailwindCSS responsive layout design",
      "reason" => "Specifies modern industry frameworks rather than basic languages."
    }
  ],
  grammar_suggestions: [
    { "original" => "Self-taught programmer.", "corrected" => "Independent developer focused on front-end web systems.", "explanation" => "Presents self-guided education in a professional engineering light." }
  ],
  job_role_recommendations: [
    { "role" => "Junior Web Developer", "score" => 60, "match_reason" => "Applies basic styling and script modifications to existing pages." }
  ]
)

puts "Creating Job Descriptions and Match Reports..."

# JD 1
jd = user.job_descriptions.create!(
  title: "Lead Rails Developer at Stripe",
  content: "Looking for a Lead Software Engineer specialized in Ruby on Rails. Must have experience with PostgreSQL database optimization, Redis cache stores, Docker containers, and testing with RSpec. Experience with React or Hotwire is a plus."
)

# Match Report
MatchReport.create!(
  resume: resume_sr,
  job_description: jd,
  match_percentage: 82,
  matching_skills: ["Ruby", "Rails", "PostgreSQL", "Redis", "Docker", "React"],
  missing_skills: ["RSpec"],
  recommended_keywords: ["RSpec unit testing", "API optimization", "Database indexes"],
  ai_tailoring_suggestions: [
    {
      "section" => "Professional Summary",
      "current_text" => "Senior Software Engineer with full stack capabilities.",
      "suggested_text" => "Senior Rails Developer with 5+ years of experience optimizing PostgreSQL and implementing background jobs, with strong frontend knowledge in React and Hotwire.",
      "reason" => "Highlights specific databases and caches requested in the Stripe job description."
    }
  ]
)

puts "Database seeded successfully!"
