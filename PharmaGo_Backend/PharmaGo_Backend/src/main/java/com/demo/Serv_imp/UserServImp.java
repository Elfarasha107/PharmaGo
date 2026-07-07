package com.demo.Serv_imp;

import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import com.demo.Entities.User;
import com.demo.Exceptions.ElementNotFoundException;
import com.demo.IO.AppResponse;
import com.demo.IO.LoginRequest;
import com.demo.IO.UserRequest;
import com.demo.IO.UserResponse;
import com.demo.Repositories.UserRepository;
import com.demo.Security.JwtUtils;
import com.demo.Services.UserServices;
import com.demo.Utils.AppUtils;

@Service
public class UserServImp implements UserServices {

    @Autowired
    UserRepository urepo;

    @Autowired
    AppUtils utils;

    @Autowired
    JwtUtils jutils;

    @Autowired
    AuthenticationManager authmanager;

    @Autowired
    PasswordEncoder passwordEncoder;

    private boolean hasText(String value) {
        return value != null && !value.trim().isEmpty();
    }

    private String cleanText(String value) {
        if (value == null) return "";
        value = value.trim();
        if (value.startsWith("\"") && value.endsWith("\"") && value.length() >= 2) {
            value = value.substring(1, value.length() - 1);
        }
        return value.trim();
    }

    private AppResponse userResponse(User user, String message) {
        AppResponse response = new AppResponse();
        response.setStatusCode(200);
        response.setSuccessMessage(message);
        response.setRole(user.getRole());
        UserResponse userResponse = utils.ConvertUserToResponse(user);
        userResponse.setRole(user.getRole());
        response.setUser(userResponse);
        return response;
    }

    @Override
    public AppResponse LogIn(LoginRequest request) {
        String loginEmail = cleanText(request.getEmail());
        String phone = cleanText(request.getPhone());

        User user;
        if (!hasText(loginEmail) && hasText(phone)) {
            user = urepo.findByPhone(phone)
                    .orElseThrow(() -> new ElementNotFoundException("User with phone not found : " + phone));
            loginEmail = user.getEmail();
        } else {
            final String emailForLookup = loginEmail;
            user = urepo.findByEmail(emailForLookup)
                    .orElseThrow(() -> new ElementNotFoundException("User with email not found : " + emailForLookup));
        }

        Authentication authentication = authmanager.authenticate(
                new UsernamePasswordAuthenticationToken(loginEmail, request.getPassword())
        );

        if (!authentication.isAuthenticated()) {
            throw new RuntimeException("Wrong Email/Phone or Password ......");
        }

        String token = jutils.generateToken(loginEmail);

        UserResponse userResponse = utils.ConvertUserToResponse(user);
        userResponse.setRole(user.getRole());

        AppResponse response = new AppResponse();
        response.setToken(token);
        response.setRole(user.getRole());
        response.setExpirationDate(jutils.extractExpirationDate(token).toString());
        response.setStatusCode(200);
        response.setSuccessMessage("Authenticated Successfully..");
        response.setUser(userResponse);

        return response;
        }

    @Override
    public AppResponse AddUser(UserRequest request) {

        AppResponse response = new AppResponse();

        String email = cleanText(request.getEmail()).toLowerCase();
        String phone = cleanText(request.getPhone());

        if (!hasText(phone)) {
            response.setStatusCode(400);
            response.setErrorMessage("Phone is required");
            return response;
        }

        if (!hasText(email)) {
            response.setStatusCode(400);
            response.setErrorMessage("Email is required");
            return response;
        }

        if (!hasText(request.getPassword())) {
            response.setStatusCode(400);
            response.setErrorMessage("Password is required");
            return response;
        }

        if (urepo.existsByPhone(phone)) {
            response.setStatusCode(409);
            response.setErrorMessage("رقم الفون موجود بالفعل");
            return response;
        }

        if (urepo.existsByEmail(email)) {
            response.setStatusCode(409);
            response.setErrorMessage("الإيميل موجود بالفعل");
            return response;
        }

        if (!hasText(request.getRole())) {
            request.setRole("user");
        }

        if (!hasText(request.getGender())) {
            request.setGender("male");
        }

        request.setEmail(email);
        request.setPhone(phone);

        User user = utils.ConvertUserToEntity(request);
        urepo.save(user);

        UserResponse userResponse = utils.ConvertUserToResponse(user);
        userResponse.setRole(user.getRole());

        response.setStatusCode(HttpStatus.CREATED.value());
        response.setSuccessMessage("تم إنشاء الحساب بنجاح");
        response.setUser(userResponse);
        response.setRole(user.getRole());

        return response;
    }

   @Override
    public AppResponse UpdateUserName(Long id, String NewName) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        String name = cleanText(NewName);

        if (!hasText(name)) {
            AppResponse response = new AppResponse();
            response.setStatusCode(400);
            response.setErrorMessage("Name is required");
            return response;
        }

    user.setName(name);
    user = urepo.save(user);

    return userResponse(user, "Name Updated Successfully...");
}

    @Override
    public AppResponse UpdateUserPhone(Long id, String NewPhone) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        String phone = cleanText(NewPhone);

        if (!hasText(phone)) {
            AppResponse response = new AppResponse();
            response.setStatusCode(400);
            response.setErrorMessage("Phone is required");
            return response;
        }

        if (urepo.existsByPhone(phone) && !phone.equals(user.getPhone())) {
            AppResponse response = new AppResponse();
            response.setStatusCode(409);
            response.setErrorMessage("رقم الفون موجود بالفعل");
            return response;
        }

        user.setPhone(phone);
        user = urepo.save(user);

        return userResponse(user, "Phone Updated Successfully...");
    }

    @Override
    public AppResponse UpdateUserPassword(Long id, UserRequest request) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        AppResponse response = new AppResponse();

        String email = cleanText(request.getEmail()).toLowerCase();
        String phone = cleanText(request.getPhone());
        String password = cleanText(request.getPassword());

        if (!hasText(password)) {
            response.setStatusCode(400);
            response.setErrorMessage("Password is required");
            return response;
        }

        boolean emailMatches = hasText(email) && email.equalsIgnoreCase(user.getEmail());
        boolean phoneMatches = hasText(phone) && phone.equals(user.getPhone());

        if (!emailMatches && !phoneMatches) {
            response.setStatusCode(400);
            response.setErrorMessage("الإيميل أو رقم الفون لا يخص الحساب الحالي");
            return response;
        }

        user.setPassword(passwordEncoder.encode(password));
        user = urepo.save(user);

        return userResponse(user, "Password Updated Successfully...");
    }

    @Override
    public AppResponse UpdateUserEmail(Long id, String newEmail) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        String email = cleanText(newEmail).toLowerCase();

        if (!hasText(email)) {
            AppResponse response = new AppResponse();
            response.setStatusCode(400);
            response.setErrorMessage("Email is required");
            return response;
        }

        if (urepo.existsByEmail(email) && !email.equalsIgnoreCase(user.getEmail())) {
            AppResponse response = new AppResponse();
            response.setStatusCode(409);
            response.setErrorMessage("الإيميل موجود بالفعل");
            return response;
        }

        user.setEmail(email);
        user = urepo.save(user);

        return userResponse(user, "Email Updated Successfully...");
    }

    @Override
    public AppResponse UpdateUserGender(Long id, String newGender) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        String gender = cleanText(newGender);

        if (!hasText(gender)) {
            AppResponse response = new AppResponse();
            response.setStatusCode(400);
            response.setErrorMessage("Gender is required");
            return response;
        }

        user.setGender(gender);
        user = urepo.save(user);

        return userResponse(user, "Gender Updated Successfully...");
    }

    @Override
    public AppResponse UpdateUserProfile(Long id, UserRequest request) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        String email = cleanText(request.getEmail());
        String phone = cleanText(request.getPhone());

        if (hasText(email) && urepo.existsByEmail(email) && !email.equalsIgnoreCase(user.getEmail())) {
            throw new RuntimeException("This Email Already Exist . Use Another One!!");
        }
        if (hasText(phone) && urepo.existsByPhone(phone) && !phone.equals(user.getPhone())) {
            throw new RuntimeException("This Phone Already Exist . Use Another One!!");
        }

        if (hasText(request.getName())) user.setName(cleanText(request.getName()));
        if (hasText(email)) user.setEmail(email);
        if (hasText(phone)) user.setPhone(phone);
        if (hasText(request.getGender())) user.setGender(cleanText(request.getGender()));

        urepo.save(user);
        AppResponse response = userResponse(user, "Profile Updated Successfully...");
        response.setToken(jutils.generateToken(user.getEmail()));
        response.setRole(user.getRole());
        response.setExpirationDate(jutils.extractExpirationDate(response.getToken()).toString());
        return response;
    }

    @Override
    public AppResponse ChangeMyPassword(String email, UserRequest request) {
        String cleanEmail = cleanText(email);
        String oldPassword = cleanText(request.getOldPassword());
        String newPassword = cleanText(request.getPassword());

        Authentication authentication = authmanager.authenticate(
                new UsernamePasswordAuthenticationToken(cleanEmail, oldPassword)
        );

        if (!authentication.isAuthenticated()) {
            throw new RuntimeException("Old password is incorrect");
        }

        User user = urepo.findByEmail(cleanEmail)
                .orElseThrow(() -> new ElementNotFoundException("User with email not found : " + cleanEmail));

        user.setPassword(passwordEncoder.encode(newPassword));
        urepo.save(user);

        return userResponse(user, "Password Updated Successfully...");
    }

    @Override
    public AppResponse ResetPasswordByEmailOrPhone(UserRequest request) {

        AppResponse response = new AppResponse();

        String email = cleanText(request.getEmail()).toLowerCase();
        String phone = cleanText(request.getPhone());
        String password = cleanText(request.getPassword());

        if (!hasText(email) && !hasText(phone)) {
            response.setStatusCode(400);
            response.setErrorMessage("Phone or Email is required");
            return response;
        }

        if (!hasText(password)) {
            response.setStatusCode(400);
            response.setErrorMessage("Password is required");
            return response;
        }

        User user = null;

        if (hasText(email)) {
            user = urepo.findByEmail(email).orElse(null);
        }

        if (user == null && hasText(phone)) {
            user = urepo.findByPhone(phone).orElse(null);
        }

        if (user == null) {
            response.setStatusCode(404);
            response.setErrorMessage("الهاتف أو الإيميل غير موجود");
            return response;
        }

        user.setPassword(passwordEncoder.encode(password));
        user = urepo.save(user);

        return userResponse(user, "Password Reset Successfully...");
    }

    @Override
    public AppResponse CheckPhone(String phone) {
        AppResponse response = new AppResponse();
        response.setStatusCode(200);
        response.setSuccessMessage(String.valueOf(urepo.existsByPhone(cleanText(phone))));
        return response;
    }

    @Override
    public AppResponse CheckEmail(String email) {
        AppResponse response = new AppResponse();

        String cleanEmail = cleanText(email).toLowerCase();

        if (!hasText(cleanEmail)) {
            response.setStatusCode(400);
            response.setErrorMessage("Email is required");
            return response;
        }

        boolean exists = urepo.existsByEmail(cleanEmail);

        response.setStatusCode(200);
        response.setSuccessMessage(String.valueOf(exists));
        return response;
    }

    @Override
    public AppResponse CheckAccount(String value) {

        AppResponse response = new AppResponse();

        String input = cleanText(value).toLowerCase();

        if (!hasText(input)) {
            response.setStatusCode(400);
            response.setErrorMessage("Phone or Email is required");
            return response;
        }

        boolean exists = urepo.existsByEmail(input) || urepo.existsByPhone(input);

        response.setStatusCode(200);
        response.setSuccessMessage(String.valueOf(exists));

        if (!exists) {
            response.setErrorMessage("الهاتف أو الإيميل غير موجود");
        }

        return response;
    }

    @Override
    public AppResponse DeleteUser(Long id) {

        AppResponse response = new AppResponse();

        User user = urepo.findById(id).orElse(null);

        if (user == null) {
            response.setStatusCode(404);
            response.setErrorMessage("User Not Found");
            return response;
        }

        UserResponse deletedUser = utils.ConvertUserToResponse(user);
        deletedUser.setRole(user.getRole());

        String role = user.getRole();

        urepo.delete(user);

        response.setStatusCode(200);
        response.setSuccessMessage("User Deleted Successfully...");
        response.setRole(role);
        response.setUser(deletedUser);

        return response;
    }

    @Override
    public AppResponse GetUserById(Long id) {
        User user = urepo.findById(id)
                .orElseThrow(() -> new ElementNotFoundException("User with Id : " + id + " -> Not Found"));

        return userResponse(user, "User Found Successfully...");
    }

    @Override
    public AppResponse GetUserByEmail(String email) {
        User user = urepo.findByEmail(cleanText(email))
                .orElseThrow(() -> new ElementNotFoundException("User with email : " + email + " -> Not Found"));

        return userResponse(user, "User Found Successfully...");
    }

    @Override
    public AppResponse GetUserByPhone(String phone) {
        User user = urepo.findByPhone(cleanText(phone))
                .orElseThrow(() -> new ElementNotFoundException("User with phone : " + phone + " -> Not Found"));

        return userResponse(user, "User Found Successfully...");
    }

    @Override
    public AppResponse GetAllUsers() {
        AppResponse response = new AppResponse();
        response.setStatusCode(200);
        response.setUserList(urepo.findAll().stream()
                .map(ent -> utils.ConvertUserToResponse(ent))
                .collect(Collectors.toList()));
        return response;
    }

    public String getUserRole(String email) {
        User user = urepo.findByEmail(cleanText(email))
                .orElseThrow(() -> new ElementNotFoundException("user with email not found : " + email));
        return user.getRole();
    }
}
