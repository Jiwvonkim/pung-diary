<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="java.util.Arrays, dao.CapsuleDAO, dao.InteractionDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    String ctxPath = request.getContextPath();
    if (me == null) {
        response.sendRedirect(ctxPath + "/login.jsp");
        return;
    }

    int capsuleId = 0;
    try {
        capsuleId = Integer.parseInt(request.getParameter("capsuleId"));
    } catch (NumberFormatException e) {
        capsuleId = 0;
    }

    String reaction = request.getParameter("reaction");
    boolean validReaction = reaction != null && Arrays.asList("heart", "laugh", "cry", "thumb").contains(reaction);

    if (!"POST".equals(request.getMethod()) || capsuleId <= 0 || !validReaction) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    CapsuleDTO target = new CapsuleDAO().findById(capsuleId);
    String role = (target == null) ? "none" : new ShareDAO().roleOf(target, me.getId());
    if (target == null || "none".equals(role) || target.isDiary() || !target.isOpenable()) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    InteractionDAO dao = new InteractionDAO();
    String current = dao.findMyReaction(capsuleId, me.getId());
    if (reaction.equals(current)) {
        dao.clearReaction(capsuleId, me.getId());
    } else {
        dao.setReaction(capsuleId, me.getId(), reaction);
    }
    response.sendRedirect(ctxPath + "/view.jsp?id=" + capsuleId + "#comments");
%>
