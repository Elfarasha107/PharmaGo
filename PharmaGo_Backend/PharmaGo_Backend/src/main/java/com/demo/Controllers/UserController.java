package com.demo.Controllers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
//import org.springframework.security.access.prepost.PreAuthorize;
//import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.demo.IO.AppResponse;
import com.demo.IO.LoginRequest;
import com.demo.IO.UserRequest;
import com.demo.Serv_imp.UserServImp;

@RestController
@RequestMapping("/users")
public class UserController {

    @Autowired
    private UserServImp userService;

    // ================= LOGIN =================
    @PostMapping("/login")
    public ResponseEntity<AppResponse> login(@RequestBody LoginRequest request) {
        AppResponse response = userService.LogIn(request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= ADD USER =================
    @PostMapping("/register")
    public ResponseEntity<AppResponse> addUser(@RequestBody UserRequest request) {
        AppResponse response = userService.AddUser(request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CHECK PHONE FOR FORGOT PASSWORD =================
    @GetMapping("/check-phone")
    public ResponseEntity<AppResponse> checkPhone(@RequestParam String phone) {
        return ResponseEntity.ok(userService.CheckPhone(phone));
    }

    // ================= CHECK Email =================
    @GetMapping("/check-email")
    public ResponseEntity<AppResponse> checkEmail(@RequestParam String email) {
        AppResponse response = userService.CheckEmail(email);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CHECK Account =================
    @GetMapping("/check-account")
    public ResponseEntity<AppResponse> checkAccount(@RequestParam String value) {
        AppResponse response = userService.CheckAccount(value);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= RESET PASSWORD BY PHONE =================
    @PostMapping("/reset-password")
    public ResponseEntity<AppResponse> resetPassword(@RequestBody UserRequest request) {
        AppResponse response = userService.ResetPasswordByEmailOrPhone(request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CURRENT LOGGED USER =================
    /*@PreAuthorize("hasAnyRole('USER', 'ADMIN', 'PHARMACY')")
    @GetMapping("/me")
    public ResponseEntity<AppResponse> getMe(Authentication authentication) {
        return ResponseEntity.ok(userService.GetUserByEmail(authentication.getName()));
    }*/
    @GetMapping("/me")
    public ResponseEntity<AppResponse> getMe(@RequestParam Long userId) {
        return ResponseEntity.ok(userService.GetUserById(userId));
    }

    // ================= UPDATE CURRENT LOGGED USER PROFILE =================
    /*@PreAuthorize("hasAnyRole('USER', 'ADMIN', 'PHARMACY')")
    @PutMapping("/me")
    public ResponseEntity<AppResponse> updateMe(Authentication authentication, @RequestBody UserRequest request) {
        AppResponse me = userService.GetUserByEmail(authentication.getName());
        Long id = me.getUser().getId();
        AppResponse response = userService.UpdateUserProfile(id, request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }*/
    @PutMapping("/me")
    public ResponseEntity<AppResponse> updateMe(@RequestParam Long userId, @RequestBody UserRequest request) {
        AppResponse response = userService.UpdateUserProfile(userId, request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= UPDATE USER NAME =================
    //@PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    @PutMapping("/{id}/name")
    public ResponseEntity<AppResponse> updateUserName(@PathVariable Long id, @RequestBody String NewName) {
        AppResponse response = userService.UpdateUserName(id, NewName);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CHANGE EMAIL =================
    //@PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    @PutMapping("/{id}/email")
    public ResponseEntity<AppResponse> updateUserEmail(@PathVariable Long id, @RequestBody String NewEmail) {
        AppResponse response = userService.UpdateUserEmail(id, NewEmail);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CHANGE PASSWORD =================
    //@PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    @PutMapping("/{id}/password")
    public ResponseEntity<AppResponse> updateUserPassword(@PathVariable Long id, @RequestBody UserRequest request) {
        AppResponse response = userService.UpdateUserPassword(id, request);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CHANGE PHONE =================
    //@PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    @PutMapping("/{id}")
    public ResponseEntity<AppResponse> updateUserPhone(@PathVariable Long id, @RequestBody String NewPhone) {
        AppResponse response = userService.UpdateUserPhone(id, NewPhone);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= CHANGE gender =================
    @PutMapping("/{id}/gender")
    public ResponseEntity<AppResponse> updateUserGender(@PathVariable Long id, @RequestBody String newGender) {
        AppResponse response = userService.UpdateUserGender(id, newGender);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= DELETE USER =================
    //@PreAuthorize("hasAnyRole('ADMIN', 'PHARMACY')")
    @DeleteMapping("/{id}")
    public ResponseEntity<AppResponse> deleteUser(@PathVariable Long id) {
        AppResponse response = userService.DeleteUser(id);
        return ResponseEntity.status(response.getStatusCode()).body(response);
    }

    // ================= GET BY ID =================
    //@PreAuthorize("hasAnyRole('ADMIN', 'PHARMACY')")
    @GetMapping("/{id}")
    public ResponseEntity<AppResponse> getById(@PathVariable Long id) {
        return ResponseEntity.ok(userService.GetUserById(id));
    }

    // ================= GET BY EMAIL =================
    //@PreAuthorize("hasAnyRole('ADMIN', 'PHARMACY')")
    @GetMapping("/email")
    public ResponseEntity<AppResponse> getByEmail(@RequestParam String email) {
        return ResponseEntity.ok(userService.GetUserByEmail(email));
    }

    // ================= GET BY PHONE =================
    //@PreAuthorize("hasAnyRole('ADMIN', 'PHARMACY')")
    @GetMapping("/phone")
    public ResponseEntity<AppResponse> getByPhone(@RequestParam String phone) {
        return ResponseEntity.ok(userService.GetUserByPhone(phone));
    }

    // ================= GET ALL =================
    //@PreAuthorize("hasAnyRole('ADMIN', 'PHARMACY')")
    @GetMapping
    public ResponseEntity<AppResponse> getAll() {
        return ResponseEntity.ok(userService.GetAllUsers());
    }
}
