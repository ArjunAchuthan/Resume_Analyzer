require 'zlib'
require 'zip'

class ResumeParserService
  def self.parse(file)
    content_type = file.content_type
    case content_type
    when 'text/plain'
      file.download.force_encoding('UTF-8')
    when 'application/pdf'
      parse_pdf(file.download)
    when 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'application/msword'
      parse_docx(file.download)
    else
      # Fallback: Extract whatever readable text exists
      data = file.download
      data.force_encoding('UTF-8').scrub('').gsub(/[^[:print:]\s]/, '')
    end
  rescue => e
    Rails.logger.error "ResumeParserService Error: #{e.message}"
    # Fallback to filename based extraction
    "Resume: #{file.filename.to_s}"
  end

  private

  def self.parse_pdf(binary_data)
    text_fragments = []

    # Scan for stream objects in the PDF
    binary_data.scan(/stream\r?\n(.*?)\r?\nendstream/m).each do |match|
      stream_content = match[0]
      begin
        decompressed = Zlib::Inflate.inflate(stream_content)
        
        # Tj Operator (parenthesized strings: (Hello World) Tj)
        decompressed.scan(/\((.*?)\)\s*Tj/i).each do |t|
          text_fragments << t[0].gsub(/\\(.)/, '\1')
        end

        # TJ Operator (array of elements: [(Hel) 5 (lo) -10 (World)] TJ)
        decompressed.scan(/\[(.*?)\]\s*TJ/i).each do |t|
          t[0].scan(/\((.*?)\)/).each do |sub_t|
            text_fragments << sub_t[0].gsub(/\\(.)/, '\1')
          end
        end
      rescue Zlib::DataError, Zlib::BufError
        # Skip streams that aren't deflate compressed
      end
    end

    if text_fragments.empty?
      # Second pass: extract any parenthesized ASCII blocks in binary data
      binary_data.scan(/\(([^)]+)\)/).each do |t|
        cleaned = t[0].strip
        if cleaned.length > 5 && cleaned.match?(/[a-zA-Z]/)
          text_fragments << cleaned.gsub(/[^[:print:]]/, '')
        end
      end
    end

    text_fragments.join(" ").gsub(/\s+/, " ").strip
  end

  def self.parse_docx(binary_data)
    text_content = []
    
    Zip::InputStream.open(StringIO.new(binary_data)) do |io|
      while entry = io.get_next_entry
        if entry.name == 'word/document.xml'
          xml_content = io.read
          # Scan for <w:t> tags containing text
          xml_content.scan(/<w:t[^>]*>(.*?)<\/w:t>/).each do |match|
            text_content << match[0]
          end
          break
        end
      end
    end

    text_content.join(" ").gsub(/<\/?[^>]*>/, "").strip
  end
end
