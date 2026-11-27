<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="java.io.File, java.util.List, dao.CapsuleDAO, dto.CapsuleDTO, dto.CapsuleFileDTO, dto.UserDTO, util.UploadUtil" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    String ctxPath = request.getContextPath();
    if (me == null) {
        response.sendRedirect(ctxPath + "/login.jsp");
        return;
    }

    int capsuleId = 0;
    try {
        capsuleId = Integer.parseInt(request.getParameter("id"));
    } catch (NumberFormatException e) {
        capsuleId = 0;
    }

    if (!"POST".equals(request.getMethod()) || capsuleId <= 0) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    CapsuleDAO dao = new CapsuleDAO();
    CapsuleDTO target = dao.findById(capsuleId);
    if (target == null || target.getOwnerId() != me.getId()) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    List<CapsuleFileDTO> targetFiles = dao.findFiles(capsuleId);
    if (dao.delete(capsuleId, me.getId())) {
        for (CapsuleFileDTO tf : targetFiles) {
            new File(UploadUtil.getUploadDir(), tf.getSavedName()).delete();
        }
    }
    response.sendRedirect(ctxPath + "/list.jsp?deleted=1");
%>
