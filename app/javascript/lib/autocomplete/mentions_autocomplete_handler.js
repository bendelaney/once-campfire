import BaseAutocompleteHandler from "lib/autocomplete/base_autocomplete_handler"
import { PUNCTUATION_PATTERN } from "lib/autocomplete/constants"

export default class extends BaseAutocompleteHandler {
  constructor(element, url, options = {}) {
    super(element, url)
    this.groupMentionAvatar = options.groupMentionAvatar || "/assets/group-mention-avatar.svg"
  }

  get groupMentions() {
    return [
      { id: "everyone", name: "Everyone", type: "group", value: "everyone", avatar_url: this.groupMentionAvatar },
      { id: "all", name: "All", type: "group", value: "all", avatar_url: this.groupMentionAvatar },
      { id: "room", name: "Room", type: "group", value: "room", avatar_url: this.groupMentionAvatar }
    ]
  }

  get pattern() {
    return new RegExp(`^@(.*?)(${PUNCTUATION_PATTERN.source}*)$`)
  }

  autocompletablesMatchingQuery(query) {
    const userMatches = super.autocompletablesMatchingQuery(query)
    const groupMatches = this.#groupMentionsMatchingQuery(query)
    return [...groupMatches, ...userMatches]
  }

  getAutocompletable(value) {
    // Check if it's a group mention first
    const groupMention = this.groupMentions.find(m => m.value === value || m.id === value || m.name === value)
    if (groupMention) {
      return groupMention
    }
    // Otherwise, get from user mentions
    return super.getAutocompletable(value)
  }

  insertAutocompletable(autocompletable, range, terminator, options = {}) {
    const attachment = autocompletable.type === "group"
      ? this.#createAttachmentForGroupMention(autocompletable)
      : this.#createAttachmentForAutocompletable(autocompletable)
    this.#insertAttachmentAndTerminatorIntoEditorAtRange(attachment, terminator, range, options)
  }

  // Override to set selector's position relative to the cursor in the editor
  getOffsetsAtPosition(position) {
    return this.#getOffsetsFromEditorAtPosition(this.#editor, position)
  }

  #escapeHtml(text) {
    const div = document.createElement("div")
    div.textContent = text
    return div.innerHTML
  }

  #createAttachmentForAutocompletable(mentionable) {
    const safeName = this.#escapeHtml(mentionable.name)
    const mention = `
      <span class="mention" sgid=${mentionable.sgid}>
        <img src="${mentionable.avatar_url}" class="avatar" alt="${safeName}">
        ${safeName}
      </span>
    `

    return new Trix.Attachment({
      content: mention,
      contentType: "application/vnd.campfire.mention",
      sgid: mentionable.sgid
    })
  }

  #insertAttachmentAndTerminatorIntoEditorAtRange(attachment, terminator, range) {
    if (range) { this.#editor.setSelectedRange(range) }
    this.#editor.insertAttachment(attachment)
    this.#editor.insertString(terminator)
  }

  get #editor() {
    return this.element.editor
  }

  #getOffsetsFromEditorAtPosition(editor, position) {
    const rect = this.#editor.getClientRectAtPosition(position)
    return rect ? rect : {}
  }

  #groupMentionsMatchingQuery(query) {
    if (!query) return this.groupMentions
    const lowerQuery = query.toLowerCase()
    return this.groupMentions.filter(mention =>
      mention.id.toLowerCase().startsWith(lowerQuery) ||
      mention.name.toLowerCase().startsWith(lowerQuery)
    )
  }

  #createAttachmentForGroupMention(groupMention) {
    const mention = `
      <span class="mention" data-mention-type="${groupMention.id}">
        <img src="${this.groupMentionAvatar}" class="avatar" alt="${groupMention.name}">
        ${groupMention.name}
      </span>
    `

    return new Trix.Attachment({
      content: mention,
      contentType: `application/vnd.campfire.group-mention#${groupMention.id}`
    })
  }
}
