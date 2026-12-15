# EPUBCheck validates the container, but a missing example can still be valid.
require "nokogiri"
require "zip"

pages = Zip::File.open(ARGV.fetch(0)) do |book|
  book.glob("EPUB/*.xhtml").map do |entry|
    Nokogiri::XML(entry.get_input_stream.read).remove_namespaces!
  end
end

listings = pages.flat_map { |page| page.css("pre code").map { |code| code.text.strip } }
(Dir["guide/examples/*.adoc"] + ["examples/sierpinski/main.go"]).each do |file|
  abort "Missing source listing: #{file}" unless listings.include?(File.read(file).strip)
end

# Look for rendered elements, not just their source text inside listings.
%w[
  h2#_the_branching_trail
  a[href="#oak"]
  img[src$="/fork.svg"]
  table
  img[src$="/trail-fork.png"]
  img[src*="/stem-"]
  aside.tip
].each do |selector|
  abort "Missing rendered example: #{selector}" unless pages.any? { |page| page.at_css(selector) }
end
