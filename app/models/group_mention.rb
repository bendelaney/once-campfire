class GroupMention
  include ActionText::Attachable

  TYPES = ["everyone", "all", "room"].freeze

  attr_reader :mention_type

  def initialize(mention_type)
    @mention_type = mention_type.to_s
    raise ArgumentError, "Invalid mention type: #{mention_type}" unless TYPES.include?(@mention_type)
  end

  def to_trix_content_attachment_partial_path
    "group_mentions/mention"
  end

  def to_attachable_partial_path
    "group_mentions/mention"
  end

  def attachable_plain_text_representation(caption = nil)
    "@#{mention_type}"
  end

  def attachable_content_type
    "application/vnd.campfire.group-mention"
  end

  def to_rich_text_attributes
    {
      "content-type" => "application/vnd.campfire.group-mention",
      "mention-type" => mention_type
    }
  end

  def ==(other)
    self.class == other.class && mention_type == other.mention_type
  end

  def hash
    [self.class, mention_type].hash
  end
end
