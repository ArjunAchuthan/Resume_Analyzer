require 'net/http'
require 'uri'
require 'json'

class OpenaiService
  OPENAI_URL = URI("https://api.openai.com/v1/chat/completions")

  def self.analyze_resume(resume_text)
    api_key = ENV['OPENAI_API_KEY']
    
    if api_key.present?
      begin
        return call_openai_for_resume_analysis(resume_text, api_key)
      rescue => e
        Rails.logger.warn "OpenAI API call failed: #{e.message}. Falling back to Mock Analysis."
      end
    end

    generate_mock_resume_analysis(resume_text)
  end

  def self.compare_resume_with_jd(resume_text, jd_text)
    api_key = ENV['OPENAI_API_KEY']

    if api_key.present?
      begin
        return call_openai_for_jd_matching(resume_text, jd_text, api_key)
      rescue => e
        Rails.logger.warn "OpenAI API call failed: #{e.message}. Falling back to Mock JD Matching."
      end
    end

    generate_mock_jd_matching(resume_text, jd_text)
  end

  private

  def self.call_openai_for_resume_analysis(resume_text, api_key)
    prompt = <<~PROMPT
      You are an expert ATS (Applicant Tracking System) algorithm.
      Analyze the following resume text and provide a structured JSON response matching this schema:
      {
        "ats_score": Integer (0 to 100),
        "summary": "Professional summary and evaluation of candidate",
        "skills_matched": ["skill1", "skill2", ...],
        "skills_missing": ["skill1", "skill2", ...],
        "improvement_suggestions": [
          {"section": "Experience/Projects/etc", "before": "Original bullet point", "after": "Improved bullet point with action verbs", "reason": "Why it's better"}
        ],
        "grammar_suggestions": [
          {"original": "Original phrase", "corrected": "Corrected phrase", "explanation": "Grammar rule or style fix"}
        ],
        "job_role_recommendations": [
          {"role": "Job title", "score": Integer (0 to 100), "match_reason": "Why this matches"}
        ]
      }
      
      Resume content:
      #{resume_text}
    PROMPT

    response = post_to_openai(prompt, api_key)
    JSON.parse(response)
  end

  def self.call_openai_for_jd_matching(resume_text, jd_text, api_key)
    prompt = <<~PROMPT
      You are an ATS matching engine.
      Compare this resume text with the job description below, and output a structured JSON response matching this schema:
      {
        "match_percentage": Integer (0 to 100),
        "matching_skills": ["skill1", "skill2", ...],
        "missing_skills": ["skill1", "skill2", ...],
        "recommended_keywords": ["keyword1", "keyword2", ...],
        "ai_tailoring_suggestions": [
          {"section": "Experience/Summary/etc", "current_text": "Original text", "suggested_text": "Tailored text to match JD requirements", "reason": "How it helps align"}
        ]
      }

      Resume:
      #{resume_text}

      Job Description:
      #{jd_text}
    PROMPT

    response = post_to_openai(prompt, api_key)
    JSON.parse(response)
  end

  def self.post_to_openai(prompt, api_key)
    http = Net::HTTP.new(OPENAI_URL.host, OPENAI_URL.port)
    http.use_ssl = true
    http.read_timeout = 30
    
    request = Net::HTTP::Post.new(OPENAI_URL.path)
    request["Content-Type"] = "application/json"
    request["Authorization"] = "Bearer #{api_key}"
    
    request.body = {
      model: "gpt-4o-mini",
      messages: [
        { role: "system", content: "You are a professional CV analyzer. Output ONLY valid JSON matching the requested schema. Do not include markdown code block formatting." },
        { role: "user", content: prompt }
      ],
      temperature: 0.3
    }.to_json

    response = http.request(request)
    
    if response.code == "200"
      body = response.body
      json_text = JSON.parse(body).dig("choices", 0, "message", "content")
      json_text = json_text.sub(/\A```json/, '').sub(/```\z/, '').strip
      json_text
    else
      raise "OpenAI responded with #{response.code}: #{response.body}"
    end
  end

  # MOCK GENERATOR FOR RESUME ANALYSIS
  def self.generate_mock_resume_analysis(resume_text)
    detected_skills = []
    all_known_skills = ["Ruby", "Ruby on Rails", "React", "JavaScript", "HTML", "CSS", "TailwindCSS", "PostgreSQL", "Git", "Docker", "AWS", "Python", "Kubernetes", "Node.js", "TypeScript", "REST APIs", "GraphQL", "RSpec", "Redis", "Hotwire", "Turbo", "Stimulus"]
    
    all_known_skills.each do |skill|
      if resume_text.downcase.include?(skill.downcase)
        detected_skills << skill
      end
    end

    detected_skills = ["Ruby", "HTML", "CSS", "Git", "Ruby on Rails"] if detected_skills.empty?
    missing_skills = (all_known_skills - detected_skills).sample(4)

    base_score = 65 + (detected_skills.length * 2)
    base_score = 92 if base_score > 92

    {
      "ats_score" => base_score,
      "summary" => "The candidate displays a solid foundation in software engineering with expertise in #{detected_skills.take(3).join(', ')}. The resume has clear layout structures, but would benefit from incorporating quantitative achievements and highlighting experience in modern workflows such as #{missing_skills.first}.",
      "skills_matched" => detected_skills,
      "skills_missing" => missing_skills,
      "improvement_suggestions" => [
        {
          "section" => "Experience",
          "before" => "Responsible for developing web applications in Ruby.",
          "after" => "Architected and delivered 3 responsive Rails web applications, reducing page load times by 25% using Hotwire and Redis caching.",
          "reason" => "Adds active verbs, quantitative metrics, and details the specific technology stack utilized."
        },
        {
          "section" => "Projects",
          "before" => "Worked on a resume analyzer tool.",
          "after" => "Designed and implemented an AI Resume Analyzer utilizing Rails 8 Active Storage and PostgreSQL, processing 500+ text extractions with 98% parser accuracy.",
          "reason" => "Highlights system complexity, performance achievements, and engineering ownership."
        }
      ],
      "grammar_suggestions" => [
        {
          "original" => "Led a team that did web development.",
          "corrected" => "Led a cross-functional web development team.",
          "explanation" => "Stronger wording eliminates filler words and sounds more professional."
        }
      ],
      "job_role_recommendations" => [
        {
          "role" => "Full Stack Rails Engineer",
          "score" => base_score + 5 > 98 ? 98 : base_score + 5,
          "match_reason" => "Strong overlap with core Ruby on Rails MVC skills and database configuration."
        },
        {
          "role" => "Software Engineer (Backend)",
          "score" => base_score - 2,
          "match_reason" => "Solid database knowledge and service class pattern implementation."
        }
      ]
    }
  end

  # MOCK GENERATOR FOR JOB DESCRIPTION MATCHING
  def self.generate_mock_jd_matching(resume_text, jd_text)
    known_keywords = ["Ruby", "Rails", "React", "Tailwind", "Docker", "PostgreSQL", "Redis", "ActiveRecord", "Hotwire", "Turbo", "Stimulus", "AWS", "CI/CD", "Kubernetes", "API", "Testing", "RSpec"]
    
    matching = []
    missing = []
    
    known_keywords.each do |kw|
      in_jd = jd_text.downcase.include?(kw.downcase)
      in_resume = resume_text.downcase.include?(kw.downcase)
      
      if in_jd && in_resume
        matching << kw
      elsif in_jd && !in_resume
        missing << kw
      end
    end

    matching = ["Ruby", "Rails"] if matching.empty?
    missing = ["PostgreSQL", "RSpec", "Docker"] if missing.empty?

    match_pct = 55 + (matching.length * 6)
    match_pct = 94 if match_pct > 94

    {
      "match_percentage" => match_pct,
      "matching_skills" => matching,
      "missing_skills" => missing,
      "recommended_keywords" => missing.map { |m| "#{m} optimization" } + ["Unit testing", "Agile methodologies"],
      "ai_tailoring_suggestions" => [
        {
          "section" => "Professional Summary",
          "current_text" => "Experienced Ruby programmer seeking new opportunities.",
          "suggested_text" => "Full Stack Rails Developer with proven expertise in #{matching.join(', ')}, specializing in building scalable web APIs and testing with #{missing.first}.",
          "reason" => "Directly aligns the summary statement with the key skills listed in the job description."
        }
      ]
    }
  end
end
