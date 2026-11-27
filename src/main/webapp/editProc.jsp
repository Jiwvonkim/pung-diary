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
    String idText = "";
    String title = "";
    String content = "";
    String openAtStr = "";
    String[] delFileValues = null;
    List<CapsuleFileDTO> newFiles = new ArrayList<CapsuleFileDTO>();
    List<File> savedFiles = new ArrayList<File>();

    try {
        MultipartRequest multi = new MultipartRequest(request, UploadUtil.getUploadDir(),
                UploadUtil.MAX_TOTAL_SIZE, "UTF-8", new DefaultFileRenamePolicy());

        idText = multi.getParameter("id");
        title = multi.getParameter("title");
        content = multi.getParameter("content");
        openAtStr = multi.getParameter("openAt");
        delFileValues = multi.getParameterValues("delFile");
        if (idText == null) idText = "";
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
            newFiles.add(fd);
        }
    } catch (java.io.IOException e) {
        String msg = e.getMessage();
        if (msg != null && msg.contains("exceeds limit")) {
            errorKey = "write.error.filesize";
        } else {
            errorKey = "write.error.upload";
        }
    }

    int capsuleId = 0;
    try {
        capsuleId = Integer.parseInt(idText);
    } catch (NumberFormatException e) {
        capsuleId = 0;
    }

    CapsuleDAO dao = new CapsuleDAO();
    CapsuleDTO current = null;
    List<CapsuleFileDTO> currentFiles = new ArrayList<CapsuleFileDTO>();
    if (capsuleId > 0) {
        current = dao.findById(capsuleId);
        if (current != null) {
            currentFiles = dao.findFiles(capsuleId);
        }
    }

    if (errorKey == null) {
        if (current == null || current.getOwnerId() != loginUser.getId() || !current.isEditable()) {
            errorKey = "edit.notallowed";
        }
    }

    Timestamp openAt = null;
    if (errorKey == null) {
        String trimmedTitle = title.trim();
        if (trimmedTitle.length() < 1 || trimmedTitle.length() > 200) {
            errorKey = "write.error.title";
        } else if (content.length() > 5000) {
            errorKey = "write.error.content";
        } else if (!current.isDiary()) {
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

    List<Integer> removeIds = new ArrayList<Integer>();
    List<File> removeDiskFiles = new ArrayList<File>();
    if (errorKey == null) {
        Set<String> wanted = new HashSet<String>();
        if (delFileValues != null) {
            wanted.addAll(Arrays.asList(delFileValues));
        }
        for (CapsuleFileDTO cf : currentFiles) {
            if (wanted.contains(String.valueOf(cf.getId()))) {
                removeIds.add(cf.getId());
                removeDiskFiles.add(new File(UploadUtil.getUploadDir(), cf.getSavedName()));
            }
        }
        for (CapsuleFileDTO nf : newFiles) {
            if (nf.getFileSize() > UploadUtil.MAX_FILE_SIZE) {
                errorKey = "write.error.filesize";
                break;
            }
        }
        if (errorKey == null && currentFiles.size() - removeIds.size() + newFiles.size() > 3) {
            errorKey = "edit.error.filecount";
        }
    }

    if (errorKey != null) {
        for (File f : savedFiles) {
            f.delete();
        }
        request.setAttribute("errorKey", errorKey);
        request.setAttribute("editId", idText);
        request.setAttribute("enteredTitle", title);
        request.setAttribute("enteredContent", content);
        request.setAttribute("enteredOpenAt", openAtStr);
        request.getRequestDispatcher("edit.jsp").forward(request, response);
        return;
    }

    CapsuleDTO changed = new CapsuleDTO();
    changed.setId(capsuleId);
    changed.setOwnerId(loginUser.getId());
    changed.setKind(current.getKind());
    changed.setTitle(title.trim());
    if (!current.isDiary() && content.trim().isEmpty()) {
        changed.setContent(current.getContent());
    } else {
        changed.setContent(content);
    }
    changed.setOpenAt(openAt);

    boolean updated;
    try {
        updated = dao.update(changed, removeIds, newFiles);
    } catch (Exception e) {
        for (File f : savedFiles) {
            f.delete();
        }
        throw e;
    }

    if (!updated) {
        for (File f : savedFiles) {
            f.delete();
        }
        request.setAttribute("errorKey", "edit.notallowed");
        request.setAttribute("editId", idText);
        request.getRequestDispatcher("edit.jsp").forward(request, response);
        return;
    }

    for (File f : removeDiskFiles) {
        f.delete();
    }
    response.sendRedirect(request.getContextPath() + "/view.jsp?id=" + capsuleId + "&edited=1");
%>
