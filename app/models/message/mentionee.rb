module Message::Mentionee
  extend ActiveSupport::Concern

  def mentionees
    if mentioned_group_mentions.any?
      # Group mention (@all, @everyone, @room) - notify all room members except creator
      room.users.where.not(id: creator_id)
    else
      # Only individual @mentions - notify mentioned users who are room members
      room.users.where(id: mentioned_users.map(&:id)).where.not(id: creator_id)
    end
  end

  private
    def mentioned_users
      if body.body
        body.body.attachables.grep(User).uniq
      else
        []
      end
    end

    def mentioned_group_mentions
      if body.body
        body.body.attachables.grep(GroupMention).uniq
      else
        []
      end
    end
end
