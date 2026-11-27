<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" errorPage="error.jsp"%>
<%@ page import="java.util.UUID, dao.CapsuleDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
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

    CapsuleDAO capsuleDao = new CapsuleDAO();
    ShareDAO shareDao = new ShareDAO();
    CapsuleDTO target = capsuleDao.findById(capsuleId);
    if (target == null || target.getOwnerId() != me.getId() || target.isDiary()) {
        response.sendRedirect(ctxPath + "/list.jsp");
        return;
    }

    String action = request.getParameter("action");
    if (action == null) {
        action = "";
    }
    String ok = null;
    String err = null;

    if ("createLink".equals(action)) {
        if (target.getShareToken() == null) {
            String token = UUID.randomUUID().toString().replace("-", "");
            capsuleDao.updateShareToken(capsuleId, me.getId(), token);
        }
        ok = "linkCreated";
    } else if ("revokeLink".equals(action)) {
        capsuleDao.updateShareToken(capsuleId, me.getId(), null);
        ok = "linkRevoked";
    } else if ("addRecipient".equals(action) || "addMember".equals(action)) {
        boolean isMemberAction = "addMember".equals(action);
        String username = request.getParameter("username");
        username = (username == null) ? "" : username.trim();
        Integer targetUserId = username.matches("[a-zA-Z0-9]{4,20}") ? shareDao.findUserIdByUsername(username) : null;

        if (targetUserId == null) {
            err = "nouser";
        } else if (targetUserId.intValue() == me.getId()) {
            err = "self";
        } else if (isMemberAction && target.isOpenable()) {
            err = "closed";
        } else {
            boolean added = isMemberAction
                    ? shareDao.addMember(capsuleId, targetUserId.intValue())
                    : shareDao.addRecipient(capsuleId, targetUserId.intValue());
            if (added) {
                ok = isMemberAction ? "memberAdded" : "recipientAdded";
            } else {
                err = "duplicate";
            }
        }
    } else if ("removeRecipient".equals(action) || "removeMember".equals(action)) {
        boolean isMemberAction = "removeMember".equals(action);
        int targetUserId = 0;
        try {
            targetUserId = Integer.parseInt(request.getParameter("userId"));
        } catch (NumberFormatException e) {
            targetUserId = 0;
        }
        if (isMemberAction && target.isOpenable()) {
            err = "closed";
        } else if (targetUserId > 0) {
            if (isMemberAction) {
                shareDao.removeMember(capsuleId, targetUserId);
                ok = "memberRemoved";
            } else {
                shareDao.removeRecipient(capsuleId, targetUserId);
                ok = "recipientRemoved";
            }
        }
    }

    String query = "?id=" + capsuleId;
    if (ok != null) {
        query += "&ok=" + ok;
    }
    if (err != null) {
        query += "&err=" + err;
    }
    response.sendRedirect(ctxPath + "/share.jsp" + query);
%>
