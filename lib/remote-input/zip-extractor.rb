require 'zip'

class RemoteInput
  class ZipExtractor
    # @param path [String, RemoteInput] The zip file to be extracted. It's
    #   passed to `Zip::File.open` of rubyzip.
    def initialize(path)
      @path = path
    end

    # Extracts the first file in the zip file.
    #
    # @yieldparam input [Zip::InputStream] The input to read the
    #   extracted file.
    # @return [Object, nil] The return value of the block. `nil` if the
    #   zip file doesn't have any files.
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

    # Extracts the specified file in the zip file.
    #
    # @param file_path [String] The path of the file in the zip file.
    # @yieldparam input [Zip::InputStream] The input to read the
    #   extracted file.
    # @return [Object, nil] The return value of the block. `nil` if the
    #   zip file doesn't have the file.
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
    # @yieldparam input [Zip::InputStream] The input to read each
    #   extracted file.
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
