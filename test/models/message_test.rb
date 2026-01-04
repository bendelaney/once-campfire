require "test_helper"

class MessageTest < ActiveSupport::TestCase
  include ActionCable::TestHelper, ActiveJob::TestHelper

  test "creating a message enqueues to push later" do
    assert_enqueued_jobs 1, only: [ Room::PushMessageJob ] do
      create_new_message_in rooms(:designers)
    end
  end

  test "all emoji" do
    assert Message.new(body: "😄🤘").plain_text_body.all_emoji?
    assert_not Message.new(body: "Haha! 😄🤘").plain_text_body.all_emoji?
    assert_not Message.new(body: "🔥\nmultiple lines\n💯").plain_text_body.all_emoji?
    assert_not Message.new(body: "🔥 💯").plain_text_body.all_emoji?
  end

  test "mentionees with user mentions" do
    message = Message.new room: rooms(:pets), body: "<div>Hey #{mention_attachment_for(:david)}</div>", creator: users(:jason), client_message_id: "earth"
    assert_equal [ users(:david) ], message.mentionees

    message_with_duplicate_mentions = Message.new room: rooms(:pets), body: "<div>Hey #{mention_attachment_for(:david)} #{mention_attachment_for(:david)}</div>", creator: users(:jason), client_message_id: "earth"
    assert_equal [ users(:david) ], message.mentionees

    message_mentioning_a_non_member = Message.new room: rooms(:pets), body: "<div>Hey #{mention_attachment_for(:kevin)}</div>", creator: users(:jason), client_message_id: "earth"
    assert_equal [], message_mentioning_a_non_member.mentionees
  end

  test "mentionees with group mentions" do
    room = rooms(:pets)
    creator = users(:jason)

    # @all should mention all room members except the creator
    message_with_all = Message.new room: room, body: "<div>Hey #{group_mention_attachment_for('all')}</div>", creator: creator, client_message_id: "test1"
    assert_equal room.users.where.not(id: creator.id).order(:id).to_a, message_with_all.mentionees.order(:id).to_a

    # @everyone should work the same way
    message_with_everyone = Message.new room: room, body: "<div>Hey #{group_mention_attachment_for('everyone')}</div>", creator: creator, client_message_id: "test2"
    assert_equal room.users.where.not(id: creator.id).order(:id).to_a, message_with_everyone.mentionees.order(:id).to_a

    # @room should work the same way
    message_with_room = Message.new room: room, body: "<div>Hey #{group_mention_attachment_for('room')}</div>", creator: creator, client_message_id: "test3"
    assert_equal room.users.where.not(id: creator.id).order(:id).to_a, message_with_room.mentionees.order(:id).to_a
  end

  private
    def create_new_message_in(room)
      room.messages.create!(creator: users(:jason), body: "Hello", client_message_id: "123")
    end
end
