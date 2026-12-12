require_relative "remote-input/cache-entry"
require_relative "remote-input/cache-path"
require_relative "remote-input/downloader"
require_relative "remote-input/zip-extractor"

class RemoteInput
  class << self
    # :call-seq:
    #   RemoteInput.open(...) -> input
    #   RemoteInput.open(...) {|input| ... } -> object
    #
    # Opens a remote file as a read-only IO-like object. See
    # RemoteInput.new for the arguments.
    #
    # If a block is given, the input to read the remote file is
    # yielded. It's closed after the block.
    #
    # See [IO](https://docs.ruby-lang.org/en/master/IO.html) for the
    # methods without documentation such as #read and #gets.
    def open(...)
      input = new(...)
      if block_given?
        begin
          yield(input)
        ensure
          input.close
        end
      else
        input
      end
    end
  end

  # Creates a new RemoteInput to read the remote file at `url`.
  #
  # The data is downloaded when it's needed for the first time. The
  # downloaded data is cached in the system cache directory. An
  # interrupted download is resumed from the downloaded part if the
  # server supports it. Redirects are followed and the download is
  # retried when it times out.
  #
  #   * `fallback_urls`: The URLs to be used in order when `url` isn't
  #     available. See RemoteInput::Downloader.new for details.
  #   * `cache_path`: The path in the system cache directory:
  #     `<cache ID>/<path in cache>`. #clear_cache removes all caches
  #     that have the same cache ID.
  #
  #     The cache ID is `example` for the following paths:
  #
  #       * `example/data.csv`
  #       * `example/sub-directory/data.csv`
  #
  #     If you specify `nil`, it's decided by `url`:
  #
  #       * `https://example.com/data.csv`:
  #         The cache ID is `example.com`
  #       * `https://example.com/sub-directory/data.csv`:
  #         The cache ID is `example.com-sub-directory`
  #   * `encoding`, `internal_encoding`, `external_encoding`: Same as
  #     `File.open`.
  #   * `http_options`: The options for HTTP. See
  #     RemoteInput::Downloader.new for details.
  #
  #: (String | URI::HTTP url, *(String | URI::HTTP) fallback_urls, ?cache_path: (String | Pathname)?, ?encoding: (String | Encoding)?, ?internal_encoding: (String | Encoding)?, ?external_encoding: (String | Encoding)?, **untyped http_options) -> void
  def initialize(url,
                 *fallback_urls,
                 cache_path: nil,
                 encoding: nil,
                 internal_encoding: nil,
                 external_encoding: nil,
                 **http_options)
    @encoding = encoding
    @internal_encoding = internal_encoding
    @external_encoding = external_encoding
    @downloader = Downloader.new(url, *fallback_urls, **http_options)
    if cache_path
      @cache_entry = CacheEntry.new(Pathname(cache_path))
    else
      @cache_entry = CacheEntry.new(URI(url))
    end
    @local_file = nil
    @closed = false
  end

  def read(maxlen=nil, out_string=nil)
    local_file.read(maxlen, out_string)
  end

  def gets(...)
    local_file.gets(...)
  end

  def readline(...)
    local_file.readline(...)
  end

  def each_line(...)
    return to_enum(__method__, ...) unless block_given?
    local_file.each_line(...)
    self
  end

  def eof?
    local_file.eof?
  end

  def seek(...)
    local_file.seek(...)
  end

  # Yields the data chunk by chunk. We can process big data without
  # waiting for the download or loading all the data into memory.
  #
  #   * Not cached: Chunks are yielded while downloading
  #   * Cached: Chunks are read from the cache
  #
  # It may reuse one `String` object for all chunks to save memory.
  # Use `dup` to keep a yielded chunk.
  #
  #: () { (String chunk) -> void } -> void
  #: () -> Enumerator[String, void]
  def each_chunk(&block)
    return to_enum(__method__) unless block_given?
    download(&block)
  end

  # Closes the input. The downloaded data is kept in the cache.
  def close
    @local_file.close if @local_file and not @local_file.closed?
    @closed = true
  end

  # Removes the cache. It removes the whole cache ID directory not
  # only the downloaded file. See `cache_path` of RemoteInput.new
  # for details.
  def clear_cache
    @cache_entry.remove
  end

  # Returns the path of the cached file like `IO#path`. It downloads
  # the data if it isn't downloaded yet. So the returned path
  # always exists.
  #
  #: () -> String
  def path
    download
    cache_path.to_s
  end
  alias_method :to_path, :path

  private

  def cache_path
    @cache_entry.path
  end

  def download(&block)
    raise IOError, "closed stream" if @closed
    @downloader.download(cache_path, &block)
  end

  def local_file
    return @local_file if @local_file
    options = {}
    options[:encoding] = @encoding if @encoding
    options[:internal_encoding] = @internal_encoding if @internal_encoding
    options[:external_encoding] = @external_encoding if @external_encoding
    @local_file = File.open(path, **options)
  end
end
