<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="java.io.File, java.util.*, java.sql.Timestamp, java.time.LocalDateTime" %>
<%@ page import="com.oreilly.servlet.MultipartRequest, com.oreilly.servlet.multipart.DefaultFileRenamePolicy" %>
<%@ page import="dao.CapsuleDAO, dto.CapsuleDTO, dto.CapsuleFileDTO, dto.UserDTO, util.UploadUtil" %>
<%
    UserDTO loginUser = (UserDTO) session.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String errorKey = null;
    String kind = "capsule";
    String title = "";
    String content = "";
    String openAtStr = "";
    List<CapsuleFileDTO> fileList = new ArrayList<CapsuleFileDTO>();
    List<File> savedFiles = new ArrayList<File>();

    try {
        MultipartRequest multi = new MultipartRequest(request, UploadUtil.getUploadDir(),
                UploadUtil.MAX_TOTAL_SIZE, "UTF-8", new DefaultFileRenamePolicy());

        if ("diary".equals(multi.getParameter("kind"))) {
            kind = "diary";
        }
        title = multi.getParameter("title");
        content = multi.getParameter("content");
        openAtStr = multi.getParameter("openAt");
        if (title == null) title = "";
        if (content == null) content = "";
        if (openAtStr == null) openAtStr = "";

        Enumeration<?> names = multi.getFileNames();
        while (names.hasMoreElements()) {
            String name = (String) names.nextElement();
            File f = multi.getFile(name);
            if (f == null) {
                continue;
            }
            savedFiles.add(f);
            CapsuleFileDTO fd = new CapsuleFileDTO();
            fd.setOriginalName(multi.getOriginalFileName(name));
            fd.setSavedName(multi.getFilesystemName(name));
            fd.setFileSize(f.length());
            fileList.add(fd);
        }
    } catch (java.io.IOException e) {
        String msg = e.getMessage();
        if (msg != null && msg.contains("exceeds limit")) {
            errorKey = "write.error.filesize";
        } else {
            errorKey = "write.error.upload";
        }
    }

    boolean diary = "diary".equals(kind);
    Timestamp openAt = null;
    if (errorKey == null) {
        String trimmedTitle = title.trim();
        if (trimmedTitle.length() < 1 || trimmedTitle.length() > 200) {
            errorKey = "write.error.title";
        } else if (content.length() > 5000) {
            errorKey = "write.error.content";
        } else if (diary) {
            openAt = new Timestamp(System.currentTimeMillis());
        } else {
            try {
                LocalDateTime parsed = LocalDateTime.parse(openAtStr);
                if (!parsed.isAfter(LocalDateTime.now())) {
                    errorKey = "write.error.openAt.past";
                } else {
                    openAt = Timestamp.valueOf(parsed);
                }
            } catch (java.time.format.DateTimeParseException e) {
                errorKey = "write.error.openAt";
            }
        }
    }
    if (errorKey == null) {
        for (CapsuleFileDTO fd : fileList) {
            if (fd.getFileSize() > UploadUtil.MAX_FILE_SIZE) {
                errorKey = "write.error.filesize";
                break;
            }
        }
    }

    if (errorKey != null) {
        for (File f : savedFiles) {
            f.delete();
        }
        request.setAttribute("errorKey", errorKey);
        request.setAttribute("enteredKind", kind);
        request.setAttribute("enteredTitle", title);
        request.setAttribute("enteredContent", content);
        request.setAttribute("enteredOpenAt", openAtStr);
        request.getRequestDispatcher("write.jsp").forward(request, response);
        return;
    }

    CapsuleDTO capsule = new CapsuleDTO();
    capsule.setOwnerId(loginUser.getId());
    capsule.setKind(kind);
    capsule.setTitle(title.trim());
    capsule.setContent(content);
    capsule.setOpenAt(openAt);

    try {
        new CapsuleDAO().insert(capsule, fileList);
    } catch (Exception e) {
        for (File f : savedFiles) {
            f.delete();
        }
        throw e;
    }
    response.sendRedirect(request.getContextPath() + "/write.jsp?saved=" + (diary ? "diary" : "1"));
%>
