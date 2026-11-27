package dto;

import java.sql.Timestamp;

public class PersonDTO {

    private int userId;
    private String username;
    private String nickname;
    private String note;
    private Timestamp notedAt;

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }

    public Timestamp getNotedAt() { return notedAt; }
    public void setNotedAt(Timestamp notedAt) { this.notedAt = notedAt; }

    public boolean isNoted() {
        return note != null && !note.isEmpty();
    }
}
