package dto;

import java.sql.Timestamp;

public class CapsuleDTO {

    private int id;
    private int ownerId;
    private String kind = "capsule";
    private String title;
    private String content;
    private Timestamp openAt;
    private Timestamp openedAt;
    private Timestamp createdAt;
    private String shareToken;
    private String ownerNickname;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }

    public String getKind() { return kind; }
    public void setKind(String kind) { this.kind = kind; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Timestamp getOpenAt() { return openAt; }
    public void setOpenAt(Timestamp openAt) { this.openAt = openAt; }

    public Timestamp getOpenedAt() { return openedAt; }
    public void setOpenedAt(Timestamp openedAt) { this.openedAt = openedAt; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getShareToken() { return shareToken; }
    public void setShareToken(String shareToken) { this.shareToken = shareToken; }

    public String getOwnerNickname() { return ownerNickname; }
    public void setOwnerNickname(String ownerNickname) { this.ownerNickname = ownerNickname; }

    public boolean isDiary() {
        return "diary".equals(kind);
    }

    public boolean isOpenable() {
        return openAt != null && !openAt.after(new Timestamp(System.currentTimeMillis()));
    }

    public String getStatus() {
        if (isDiary()) {
            return "diary";
        }
        if (openedAt != null) {
            return "opened";
        }
        return isOpenable() ? "openable" : "sealed";
    }

    public boolean isEditable() {
        return isDiary() || "sealed".equals(getStatus());
    }

    private long remainMillis() {
        if (openAt == null) {
            return 0;
        }
        long diff = openAt.getTime() - System.currentTimeMillis();
        return diff > 0 ? diff : 0;
    }

    public long getRemainDays() { return remainMillis() / 86400000L; }
    public long getRemainHours() { return (remainMillis() / 3600000L) % 24; }
    public long getRemainMinutes() { return (remainMillis() / 60000L) % 60; }
}
