package dto;

public class CapsuleFileDTO {

    private int id;
    private int capsuleId;
    private String originalName;
    private String savedName;
    private long fileSize;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getCapsuleId() { return capsuleId; }
    public void setCapsuleId(int capsuleId) { this.capsuleId = capsuleId; }

    public String getOriginalName() { return originalName; }
    public void setOriginalName(String originalName) { this.originalName = originalName; }

    public String getSavedName() { return savedName; }
    public void setSavedName(String savedName) { this.savedName = savedName; }

    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }
}