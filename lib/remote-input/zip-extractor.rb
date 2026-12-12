require 'zip'

class RemoteInput
  class ZipExtractor
    # Creates a new RemoteInput::ZipExtractor to extract `path`.
    # `path` is passed to `Zip::File.open` of rubyzip.
    #
    #: (String | RemoteInput path) -> void
    def initialize(path)
      @path = path
    end

    # Extracts the first file in the zip file.
    #
    # The input to read the extracted file is yielded.
    #
    # It returns the return value of the block. It returns `nil` if
    # the zip file doesn't have any files.
    #
    #: [T] () { (Zip::InputStream input) -> T } -> T?
    def extract_first_file
      Zip::File.open(@path) do |zip_file|
        zip_file.each do |entry|
          next unless entry.file?

          entry.get_input_stream do |input|
            return yield(input)
          end
        end
      end
      nil
    end

    # Extracts the file at `file_path` in the zip file.
    #
    # The input to read the extracted file is yielded.
    #
    # It returns the return value of the block. It returns `nil` if
    # the zip file doesn't have the file.
    #
    #: [T] (String file_path) { (Zip::InputStream input) -> T } -> T?
    def extract_file(file_path)
      Zip::File.open(@path) do |zip_file|
        zip_file.each do |entry|
          next unless entry.file?
          next unless entry.name == file_path

          entry.get_input_stream do |input|
            return yield(input)
          end
        end
      end
      nil
    end

    # Extracts all files in the zip file.
    #
    # The input to read each extracted file is yielded.
    #
    #: () { (Zip::InputStream input) -> void } -> void
    def extract_files
      Zip::File.open(@path) do |zip_file|
        zip_file.each do |entry|
          next unless entry.file?

          entry.get_input_stream do |input|
            yield(input)
          end
        end
      end
    end
  end
end
