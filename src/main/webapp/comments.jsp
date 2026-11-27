<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Map, dao.CapsuleDAO, dao.InteractionDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<fmt:setLocale value="${param.lang}" />
<fmt:setBundle basename="messages" />
<%
    UserDTO cmMe = (UserDTO) session.getAttribute("loginUser");
    int cmCapsuleId = 0;
    try {
        cmCapsuleId = Integer.parseInt(request.getParameter("capsuleId"));
    } catch (NumberFormatException e) {
        cmCapsuleId = 0;
    }

    CapsuleDTO cmCap = (cmMe != null && cmCapsuleId > 0) ? new CapsuleDAO().findById(cmCapsuleId) : null;
    String cmRole = (cmCap == null) ? "none" : new ShareDAO().roleOf(cmCap, cmMe.getId());
    boolean cmAllowed = cmCap != null && !"none".equals(cmRole) && !cmCap.isDiary() && cmCap.isOpenable();

    String[] reactionCodes = { "heart", "laugh", "cry", "thumb" };
    String[] reactionEmojis = { "❤️", "😂", "😢", "👍" };
    Map<String, Integer> reactionCounts = null;
    String myReaction = null;

    if (cmAllowed) {
        InteractionDAO cmDao = new InteractionDAO();
        reactionCounts = cmDao.countReactions(cmCapsuleId);
        myReaction = cmDao.findMyReaction(cmCapsuleId, cmMe.getId());
        request.setAttribute("cmComments", cmDao.findComments(cmCapsuleId));
        request.setAttribute("cmMeId", cmMe.getId());
        request.setAttribute("cmIsOwner", "owner".equals(cmRole));
    }
    request.setAttribute("cmAllowed", cmAllowed);
    String cmCtx = request.getContextPath();
%>
<c:if test="${cmAllowed}">
    <div id="comments" class="comment-box">
        <h3><fmt:message key="reaction.title" /></h3>
        <div class="reactions">
            <% for (int i = 0; i < reactionCodes.length; i++) {
                   int cnt = reactionCounts.containsKey(reactionCodes[i]) ? reactionCounts.get(reactionCodes[i]) : 0;
                   boolean mine = reactionCodes[i].equals(myReaction); %>
            <form action="<%= cmCtx %>/reactProc.jsp" method="post" style="display:inline;">
                <input type="hidden" name="capsuleId" value="<%= cmCapsuleId %>">
                <input type="hidden" name="reaction" value="<%= reactionCodes[i] %>">
                <button type="submit" class="reaction-btn<%= mine ? " mine" : "" %>"><%= reactionEmojis[i] %> <%= cnt %></button>
            </form>
            <% } %>
        </div>

        <h3><fmt:message key="comment.title" /></h3>
        <c:if test="${param.cerr == '1'}">
            <p class="error"><fmt:message key="comment.error" /></p>
        </c:if>
        <c:choose>
            <c:when test="${empty cmComments}">
                <p><fmt:message key="comment.none" /></p>
            </c:when>
            <c:otherwise>
                <c:forEach var="cm" items="${cmComments}">
                    <div class="comment-item">
                        <strong><c:out value="${cm.nickname}" /></strong>
                        <span class="hint"><fmt:formatDate value="${cm.createdAt}" pattern="yyyy-MM-dd HH:mm" /></span>
                        <c:if test="${cm.userId == cmMeId || cmIsOwner}">
                            <form action="<%= cmCtx %>/commentProc.jsp" method="post" style="display:inline;" onsubmit="return confirmCommentDelete();">
                                <input type="hidden" name="capsuleId" value="<%= cmCapsuleId %>">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="commentId" value="${cm.id}">
                                <button type="submit" class="btn btn-del"><fmt:message key="comment.delete" /></button>
                            </form>
                        </c:if>
                        <div class="comment-text"><c:out value="${cm.content}" /></div>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>

        <form action="<%= cmCtx %>/commentProc.jsp" method="post" onsubmit="return validateComment(this);">
            <input type="hidden" name="capsuleId" value="<%= cmCapsuleId %>">
            <input type="hidden" name="action" value="add">
            <textarea name="content" rows="3" maxlength="500" placeholder="<fmt:message key='comment.placeholder' />"></textarea>
            <button type="submit"><fmt:message key="comment.submit" /></button>
        </form>
        <script>
        function validateComment(f) {
            var text = f.content.value.trim();
            if (text.length < 1 || text.length > 500) {
                alert("<fmt:message key='comment.js.empty' />");
                f.content.focus();
                return false;
            }
            return true;
        }
        function confirmCommentDelete() {
            return confirm("<fmt:message key='comment.confirm.delete' />");
        }
        </script>
    </div>
</c:if>
