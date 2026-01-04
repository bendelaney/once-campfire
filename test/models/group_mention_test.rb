require "test_helper"

class GroupMentionTest < ActiveSupport::TestCase
  test "valid types" do
    assert_nothing_raised { GroupMention.new("everyone") }
    assert_nothing_raised { GroupMention.new("all") }
    assert_nothing_raised { GroupMention.new("room") }
  end

  test "invalid type raises ArgumentError" do
    assert_raises(ArgumentError) { GroupMention.new("invalid") }
    assert_raises(ArgumentError) { GroupMention.new("") }
    assert_raises(ArgumentError) { GroupMention.new(nil) }
  end

  test "attachable_plain_text_representation" do
    assert_equal "@everyone", GroupMention.new("everyone").attachable_plain_text_representation
    assert_equal "@all", GroupMention.new("all").attachable_plain_text_representation
    assert_equal "@room", GroupMention.new("room").attachable_plain_text_representation
  end

  test "attachable_content_type" do
    assert_equal "application/vnd.campfire.group-mention", GroupMention.new("all").attachable_content_type
  end

  test "to_rich_text_attributes" do
    attrs = GroupMention.new("everyone").to_rich_text_attributes
    assert_equal "application/vnd.campfire.group-mention", attrs["content-type"]
    assert_equal "everyone", attrs["mention-type"]
  end

  test "equality" do
    assert_equal GroupMention.new("all"), GroupMention.new("all")
    assert_not_equal GroupMention.new("all"), GroupMention.new("everyone")
  end
end
