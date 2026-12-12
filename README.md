# Red Remote Input

[![Test](https://github.com/red-data-tools/red-remote-input/actions/workflows/test.yml/badge.svg)](https://github.com/red-data-tools/red-remote-input/actions/workflows/test.yml)

## Description

Red Remote Input is a Ruby library designed to read a remote file as a read-only IO-like object.

You can use this library when you need to download and cache remote files automatically.

## Main features

  * Download: It follows redirects, retries on timeout and resumes an interrupted download automatically
  * Cache: A downloaded file is cached automatically in the system cache directory for your platform
  * IO-like: You can pass the input to libraries that read from IO such as CSV

## Install

To install Red Remote Input:

```console
$ gem install red-remote-input
```

## Usage

Use `RemoteInput.open` to read a remote file like a local file:

```ruby
require "remote-input"

RemoteInput.open("https://example.com/data.txt") do |input|
  input.each_line do |line|
    # Your code to process each line
  end
end
```

In this example, the file is downloaded and cached when `each_line` is called, not when `RemoteInput.open` is called. The cache is used after that, even in later runs. It isn't updated even if the remote file is changed. Replace `https://example.com/data.txt` with the URL of your remote file.

Pass the input to CSV to parse a remote CSV file:

```ruby
require "csv"
require "remote-input"

RemoteInput.open("https://example.com/data.csv") do |input|
  csv = CSV.new(input, headers: true)
  csv.each do |row|
    # Your code to process each row
  end
end
```

In this example, CSV reads the input like an IO. You can pass the input to other libraries that read from IO in the same way.

Use `RemoteInput::ZipExtractor` to read files in a remote zip file:

```ruby
require "remote-input"

RemoteInput.open("https://example.com/data.zip") do |zip_input|
  zip_extractor = RemoteInput::ZipExtractor.new(zip_input)
  zip_extractor.extract_files do |input|
    # Your code to process each input
  end
end
```

In this example, each `input` reads a file in the zip directly from the zip file. The files aren't saved as local files.

See the API documentation for details such as:

  * `RemoteInput.new` for the options of `RemoteInput.open` such as `cache_path`, redirects, retries and resuming an interrupted download
  * `RemoteInput#clear_cache` for removing the cache
  * `RemoteInput#each_chunk` for processing data while downloading
  * `RemoteInput::ZipExtractor#extract_file` for reading only one file in a zip

## Contributing

Please create a fork, make your proposed changes, and submit a pull request.

## License

The MIT License
