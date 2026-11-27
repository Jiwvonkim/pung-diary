package servlet;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

import dao.CapsuleDAO;
import dao.ShareDAO;
import dto.CapsuleDTO;
import dto.CapsuleFileDTO;
import dto.UserDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.UploadUtil;

@WebServlet("/download")
public class DownloadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        UserDTO user = (session == null) ? null : (UserDTO) session.getAttribute("loginUser");
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int fileId;
        try {
            fileId = Integer.parseInt(req.getParameter("fileId"));
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        CapsuleFileDTO file;
        CapsuleDTO capsule;
        String role = "none";
        try {
            CapsuleDAO dao = new CapsuleDAO();
            file = dao.findFileById(fileId);
            capsule = (file == null) ? null : dao.findById(file.getCapsuleId());
            if (capsule != null) {
                role = new ShareDAO().roleOf(capsule, user.getId());
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }

        if (file == null || capsule == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        if ("none".equals(role) || !capsule.isOpenable()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        File target = new File(UploadUtil.getUploadDir(), file.getSavedName());
        if (!target.isFile()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String encoded = URLEncoder.encode(file.getOriginalName(), StandardCharsets.UTF_8).replace("+", "%20");
        resp.setContentType("application/octet-stream");
        resp.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + encoded);
        resp.setContentLengthLong(target.length());

        try (InputStream in = new FileInputStream(target);
             OutputStream out = resp.getOutputStream()) {
            in.transferTo(out);
        }
    }
}
