<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dao.CapsuleDAO, dao.ShareDAO, dto.CapsuleDTO, dto.UserDTO" %>
<%
    UserDTO me = (UserDTO) session.getAttribute("loginUser");
    if (me == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>
<%
    int capsuleId = 0;
    try {
        capsuleId = Integer.parseInt(request.getParameter("id"));
    } catch (NumberFormatException e) {
        capsuleId = 0;
    }

    CapsuleDAO viewDao = new CapsuleDAO();
    ShareDAO viewShare = new ShareDAO();
    CapsuleDTO viewCap = (capsuleId > 0) ? viewDao.findById(capsuleId) : null;
    String viewRole = (viewCap == null) ? "none" : viewShare.roleOf(viewCap, me.getId());

    if (!"none".equals(viewRole)) {
        boolean isOwner = "owner".equals(viewRole);
        String viewStatus = viewCap.getStatus();
        String viewMode;
        if (viewCap.isDiary()) {
            viewMode = "content";
        } else if (isOwner) {
            viewMode = "opened".equals(viewStatus) ? "content" : ("openable".equals(viewStatus) ? "ready" : "locked");
        } else {
            viewMode = viewCap.isOpenable() ? "content" : "locked";
        }

        pageContext.setAttribute("cap", viewCap);
        pageContext.setAttribute("role", viewRole);
        pageContext.setAttribute("viewMode", viewMode);
        pageContext.setAttribute("senderName", isOwner ? "" : viewShare.findNickname(viewCap.getOwnerId()));

        if ("content".equals(viewMode)) {
            pageContext.setAttribute("files", viewDao.findFiles(capsuleId));
            if (!viewCap.isDiary()) {
                pageContext.setAttribute("members", viewShare.findMembers(capsuleId));
            }
        } else if ("member".equals(viewRole)) {
            pageContext.setAttribute("myMember", viewShare.findMember(capsuleId, me.getId()));
        }
    }
%>
<c:if test="${not empty cap && (param.edited == '1' || param.noted == '1')}">
    <p class="notice">
        <c:choose>
            <c:when test="${param.noted == '1'}"><fmt:message key="note.saved" /></c:when>
            <c:otherwise><fmt:message key="view.edited" /></c:otherwise>
        </c:choose>
    </p>
    <script>
    window.onload = function () {
        alert("<c:choose><c:when test="${param.noted == '1'}"><fmt:message key='note.saved' /></c:when><c:otherwise><fmt:message key='view.edited' /></c:otherwise></c:choose>");
    };
    </script>
</c:if>
<c:choose>
    <c:when test="${empty cap}">
        <p class="error"><fmt:message key="view.notfound" /></p>
        <p><a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a></p>
    </c:when>

    <c:when test="${viewMode == 'locked'}">
        <div class="lock-box">
            <img class="bottle-big bottle-float" src="<%= ctx %>/img/bottle.png" alt="">
            <h3><c:out value="${cap.title}" /></h3>
            <c:if test="${role != 'owner'}">
                <p><fmt:message key="view.from" /> : <c:out value="${senderName}" /></p>
            </c:if>
            <p><fmt:message key="view.locked.title" /></p>
            <p><fmt:message key="view.locked.desc" /></p>
            <p><fmt:message key="view.openAt" /> : <fmt:formatDate value="${cap.openAt}" pattern="yyyy-MM-dd HH:mm" /></p>
            <p><fmt:message key="view.remain" /> :
                <fmt:message key="list.remain">
                    <fmt:param value="${cap.remainDays}" />
                    <fmt:param value="${cap.remainHours}" />
                    <fmt:param value="${cap.remainMinutes}" />
                </fmt:message>
            </p>
            <c:if test="${role == 'owner'}">
                <div class="actions">
                    <a href="<%= ctx %>/edit.jsp?id=${cap.id}" class="btn btn-edit"><fmt:message key="view.edit" /></a>
                    <a href="<%= ctx %>/share.jsp?id=${cap.id}" class="btn btn-share"><fmt:message key="view.share" /></a>
                    <form action="<%= ctx %>/deleteProc.jsp" method="post" onsubmit="return confirmDelete();">
                        <input type="hidden" name="id" value="${cap.id}">
                        <button type="submit" class="btn btn-del"><fmt:message key="view.delete" /></button>
                    </form>
                </div>
            </c:if>
            <p><a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a></p>
        </div>
        <c:if test="${role == 'member'}">
            <div class="note-box">
                <h3><fmt:message key="view.member.note.title" /></h3>
                <p class="hint"><fmt:message key="view.member.note.desc" /></p>
                <form action="<%= ctx %>/noteProc.jsp" method="post" onsubmit="return validateNote(this);">
                    <input type="hidden" name="id" value="${cap.id}">
                    <textarea name="note" rows="6"><c:out value="${myMember.note}" /></textarea>
                    <button type="submit"><fmt:message key="note.save" /></button>
                </form>
            </div>
        </c:if>
    </c:when>

    <c:when test="${viewMode == 'ready'}">
        <div class="ready-box">
            <img class="bottle-big bottle-float" src="<%= ctx %>/img/bottle.png" alt="">
            <h3><c:out value="${cap.title}" /></h3>
            <p><fmt:message key="view.openable.title" /></p>
            <p><fmt:message key="view.openable.desc" /></p>
            <form action="openProc.jsp" method="post">
                <input type="hidden" name="id" value="${cap.id}">
                <button type="submit"><fmt:message key="view.open" /></button>
            </form>
            <div class="actions">
                <a href="<%= ctx %>/share.jsp?id=${cap.id}" class="btn btn-share"><fmt:message key="view.share" /></a>
                <form action="<%= ctx %>/deleteProc.jsp" method="post" onsubmit="return confirmDelete();">
                    <input type="hidden" name="id" value="${cap.id}">
                    <button type="submit" class="btn btn-del"><fmt:message key="view.delete" /></button>
                </form>
                <a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a>
            </div>
        </div>
    </c:when>

    <c:otherwise>
        <c:if test="${param.boom == '1' && role == 'owner' && not cap.diary}">
            <div class="boom-wrap">
                <div class="open-stage">
                    <img class="of of1" src="<%= ctx %>/img/open-1.png" alt="">
                    <img class="of of2" src="<%= ctx %>/img/open-2.png" alt="">
                    <img class="of of3" src="<%= ctx %>/img/open-3.png" alt="">
                    <img class="of of4" src="<%= ctx %>/img/open-4.png" alt="">
                    <div class="boom-text"><fmt:message key="view.boom" /></div>
                </div>
            </div>
        </c:if>
        <div class="${param.boom == '1' && role == 'owner' && not cap.diary ? 'reveal' : ''}">
            <h2><c:out value="${cap.title}" /></h2>
            <p>
                <c:choose>
                    <c:when test="${cap.diary}">
                        <fmt:message key="view.created" /> : <fmt:formatDate value="${cap.createdAt}" pattern="yyyy-MM-dd HH:mm" />
                    </c:when>
                    <c:otherwise>
                        <fmt:message key="view.openAt" /> : <fmt:formatDate value="${cap.openAt}" pattern="yyyy-MM-dd HH:mm" />
                    </c:otherwise>
                </c:choose>
                <c:if test="${role != 'owner'}">
                    <br><fmt:message key="view.from" /> : <c:out value="${senderName}" />
                </c:if>
            </p>
            <h3><fmt:message key="view.content" /></h3>
            <div class="capsule-body"><c:out value="${cap.content}" /></div>

            <c:if test="${not cap.diary}">
                <c:set var="noteCount" value="0" />
                <c:forEach var="m" items="${members}">
                    <c:if test="${m.noted}">
                        <c:if test="${noteCount == 0}">
                            <h3><fmt:message key="view.notes.title" /></h3>
                        </c:if>
                        <c:set var="noteCount" value="${noteCount + 1}" />
                        <p class="note-author"><c:out value="${m.nickname}" /></p>
                        <div class="capsule-body"><c:out value="${m.note}" /></div>
                    </c:if>
                </c:forEach>
            </c:if>

            <h3><fmt:message key="view.files" /></h3>
            <c:choose>
                <c:when test="${empty files}">
                    <p><fmt:message key="view.nofiles" /></p>
                </c:when>
                <c:otherwise>
                    <ul class="file-list">
                        <c:forEach var="f" items="${files}">
                            <li>
                                <a href="<%= ctx %>/download?fileId=${f.id}"><c:out value="${f.originalName}" /></a>
                                (<fmt:formatNumber value="${f.fileSize / 1024}" maxFractionDigits="1" /> KB)
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>

            <c:if test="${not cap.diary}">
                <jsp:include page="comments.jsp">
                    <jsp:param name="capsuleId" value="${cap.id}" />
                    <jsp:param name="lang" value="${lang}" />
                </jsp:include>
            </c:if>

            <div class="actions">
                <c:if test="${role == 'owner'}">
                    <c:if test="${cap.editable}">
                        <a href="<%= ctx %>/edit.jsp?id=${cap.id}" class="btn btn-edit"><fmt:message key="view.edit" /></a>
                    </c:if>
                    <c:if test="${not cap.diary}">
                        <a href="<%= ctx %>/share.jsp?id=${cap.id}" class="btn btn-share"><fmt:message key="view.share" /></a>
                    </c:if>
                    <form action="<%= ctx %>/deleteProc.jsp" method="post" onsubmit="return confirmDelete();">
                        <input type="hidden" name="id" value="${cap.id}">
                        <button type="submit" class="btn btn-del"><fmt:message key="view.delete" /></button>
                    </form>
                </c:if>
                <a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a>
            </div>
        </div>
    </c:otherwise>
</c:choose>
<script>
function confirmDelete() {
    return confirm("<fmt:message key='list.confirm.delete' />");
}
function validateNote(f) {
    if (f.note.value.length > 2000) {
        alert("<fmt:message key='note.error.length' />");
        f.note.focus();
        return false;
    }
    return true;
}
</script>
<%@ include file="footer.jsp" %>
