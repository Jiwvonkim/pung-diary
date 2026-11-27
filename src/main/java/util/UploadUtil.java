package util;

import java.io.File;

public class UploadUtil {

    public static final int MAX_FILE_SIZE = 10 * 1024 * 1024;
    public static final int MAX_TOTAL_SIZE = 30 * 1024 * 1024;

    public static String getUploadDir() {
        File dir = new File(System.getProperty("user.home"), "capsule_uploads");
        if (!dir.exists()) {
            dir.mkdirs();
        }
        return dir.getAbsolutePath();
    }
}