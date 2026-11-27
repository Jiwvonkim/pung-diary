<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Arrays, java.util.List, dao.CapsuleDAO, dao.ShareDAO, dto.CapsuleDTO, dto.PersonDTO, dto.UserDTO, util.HtmlUtil" %>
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

    CapsuleDTO shareCap = (capsuleId > 0) ? new CapsuleDAO().findById(capsuleId) : null;
    String shareState = "none";
    if (shareCap != null && shareCap.getOwnerId() == me.getId()) {
        shareState = shareCap.isDiary() ? "diary" : "ok";
    }
    pageContext.setAttribute("shareState", shareState);

    if ("ok".equals(shareState)) {
        ShareDAO shareDao = new ShareDAO();
        pageContext.setAttribute("cap", shareCap);
        pageContext.setAttribute("recipients", shareDao.findRecipients(capsuleId));
        pageContext.setAttribute("members", shareDao.findMembers(capsuleId));
        pageContext.setAttribute("canChangeMembers", !shareCap.isOpenable());

        if (shareCap.getShareToken() != null) {
            int port = request.getServerPort();
            String portPart = (port == 80 || port == 443) ? "" : ":" + port;
            String link = request.getScheme() + "://" + request.getServerName() + portPart
                    + request.getContextPath() + "/shared.jsp?token=" + shareCap.getShareToken();
            pageContext.setAttribute("shareLink", link);
        }
    }

    List<String> okCodes = Arrays.asList("linkCreated", "linkRevoked", "recipientAdded", "recipientRemoved", "memberAdded", "memberRemoved");
    List<String> errCodes = Arrays.asList("nouser", "self", "duplicate", "closed");
    String okParam = request.getParameter("ok");
    String errParam = request.getParameter("err");
    if (okParam != null && okCodes.contains(okParam)) {
        pageContext.setAttribute("okKey", "share.msg." + okParam);
    }
    if (errParam != null && errCodes.contains(errParam)) {
        pageContext.setAttribute("errKey", "share.err." + errParam);
    }
%>
<c:choose>
    <c:when test="${shareState == 'none'}">
        <p class="error"><fmt:message key="view.notfound" /></p>
        <p><a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a></p>
    </c:when>
    <c:when test="${shareState == 'diary'}">
        <p class="error"><fmt:message key="share.diary" /></p>
        <p><a href="<%= ctx %>/list.jsp" class="btn btn-back"><fmt:message key="view.back" /></a></p>
    </c:when>
    <c:otherwise>
        <h2><fmt:message key="share.title" /></h2>
        <p><strong><c:out value="${cap.title}" /></strong></p>
        <p><a href="<%= ctx %>/view.jsp?id=${cap.id}" class="btn btn-back"><fmt:message key="share.back" /></a></p>

        <c:if test="${not empty okKey}">
            <p class="notice"><fmt:message key="${okKey}" /></p>
        </c:if>
        <c:if test="${not empty errKey}">
            <p class="error"><fmt:message key="${errKey}" /></p>
        </c:if>

        <section class="share-section">
            <h3><fmt:message key="share.link.title" /></h3>
            <p class="hint"><fmt:message key="share.link.desc" /></p>
            <c:choose>
                <c:when test="${empty shareLink}">
                    <p><fmt:message key="share.link.none" /></p>
                    <form action="shareProc.jsp" method="post">
                        <input type="hidden" name="id" value="${cap.id}">
                        <input type="hidden" name="action" value="createLink">
                        <button type="submit"><fmt:message key="share.link.create" /></button>
                    </form>
                </c:when>
                <c:otherwise>
                    <input type="text" id="shareLinkBox" class="share-link" readonly value="<c:out value="${shareLink}" />">
                    <div class="actions">
                        <button type="button" onclick="copyLink()"><fmt:message key="share.link.copy" /></button>
                        <form action="shareProc.jsp" method="post" onsubmit="return confirmRevoke();">
                            <input type="hidden" name="id" value="${cap.id}">
                            <input type="hidden" name="action" value="revokeLink">
                            <button type="submit"><fmt:message key="share.link.revoke" /></button>
                        </form>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <section class="share-section">
            <h3><fmt:message key="share.recipients.title" /></h3>
            <c:choose>
                <c:when test="${empty recipients}">
                    <p><fmt:message key="share.recipients.none" /></p>
                </c:when>
                <c:otherwise>
                    <ul>
                        <c:forEach var="r" items="${recipients}">
                            <li>
                                <c:out value="${r.nickname}" /> (<c:out value="${r.username}" />)
                                <form action="shareProc.jsp" method="post" style="display:inline;">
                                    <input type="hidden" name="id" value="${cap.id}">
                                    <input type="hidden" name="action" value="removeRecipient">
                                    <input type="hidden" name="userId" value="${r.userId}">
                                    <button type="submit" class="btn btn-del"><fmt:message key="share.remove" /></button>
                                </form>
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
            <form action="shareProc.jsp" method="post" onsubmit="return validateUser(this);">
                <input type="hidden" name="id" value="${cap.id}">
                <input type="hidden" name="action" value="addRecipient">
                <label><fmt:message key="share.username" />
                    <input type="text" name="username" maxlength="20">
                </label>
                <button type="submit"><fmt:message key="share.recipients.add" /></button>
            </form>
        </section>

        <section class="share-section">
            <h3><fmt:message key="share.members.title" /></h3>
            <p class="hint"><fmt:message key="share.members.desc" /></p>
            <c:choose>
                <c:when test="${empty members}">
                    <p><fmt:message key="share.members.none" /></p>
                </c:when>
                <c:otherwise>
                    <ul>
                        <c:forEach var="m" items="${members}">
                            <li>
                                <c:out value="${m.nickname}" /> (<c:out value="${m.username}" />)
                                -
                                <c:choose>
                                    <c:when test="${m.noted}"><fmt:message key="share.members.noted" /></c:when>
                                    <c:otherwise><fmt:message key="share.members.notyet" /></c:otherwise>
                                </c:choose>
                                <c:if test="${canChangeMembers}">
                                    <form action="shareProc.jsp" method="post" style="display:inline;">
                                        <input type="hidden" name="id" value="${cap.id}">
                                        <input type="hidden" name="action" value="removeMember">
                                        <input type="hidden" name="userId" value="${m.userId}">
                                        <button type="submit" class="btn btn-del"><fmt:message key="share.remove" /></button>
                                    </form>
                                </c:if>
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
            <c:choose>
                <c:when test="${canChangeMembers}">
                    <form action="shareProc.jsp" method="post" onsubmit="return validateUser(this);">
                        <input type="hidden" name="id" value="${cap.id}">
                        <input type="hidden" name="action" value="addMember">
                        <label><fmt:message key="share.username" />
                            <input type="text" name="username" maxlength="20">
                        </label>
                        <button type="submit"><fmt:message key="share.members.add" /></button>
                    </form>
                </c:when>
                <c:otherwise>
                    <p class="hint"><fmt:message key="share.members.closed" /></p>
                </c:otherwise>
            </c:choose>
        </section>

        <script>
        function copyLink() {
            var box = document.getElementById("shareLinkBox");
            box.select();
            try {
                document.execCommand("copy");
                alert("<fmt:message key='share.link.copied' />");
            } catch (e) {
            }
        }
        function confirmRevoke() {
            return confirm("<fmt:message key='share.link.confirm' />");
        }
        function validateUser(f) {
            if (!/^[a-zA-Z0-9]{4,20}$/.test(f.username.value.trim())) {
                alert("<fmt:message key='join.error.username' />");
                f.username.focus();
                return false;
            }
            return true;
        }
        </script>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
