drop database if exists social_network_ss12;
CREATE DATABASE social_network_ss12;
use social_network_ss12;

CREATE TABLE users(
	user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
	post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id  INT,
    content  TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)  ON DELETE CASCADE
);

CREATE TABLE comments (
	comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT ,
    user_id INT ,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP, 

    FOREIGN KEY (post_id) REFERENCES  posts(post_id) ON DELETE CASCADE,
	FOREIGN KEY (user_id) REFERENCES  users(user_id) ON DELETE CASCADE
);

CREATE TABLE friends(
	user_id INT ,
    friend_id INT, 
    status VARCHAR(20) CHECK (status IN ('pending','accepted')),
    PRIMARY KEY (user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES users (user_id) ON DELETE CASCADE,
    CHECK (user_id != friend_id)
);

CREATE TABLE likes(
	user_id INT ,
    post_id INT ,
    PRIMARY KEY (user_id,post_id),
	FOREIGN KEY (user_id)  REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id)  REFERENCES posts(post_id) ON DELETE CASCADE
);

INSERT INTO users(username,password, email) 
VALUES 
('Vu Anh Duc','123','vuanhduc@gmail.com'),
('Nguyen Hai Duong','123','haiduong@gmail.com'),
('Minh Hieu','123','minhhieu@gmail.com');

-- Posts
INSERT INTO posts(user_id, content) VALUES
(1, 'Hello world'),
(2, 'My first post'),
(3, 'Good morning');

-- Likes
INSERT INTO likes(user_id, post_id) VALUES
(2,1),
(3,1),
(1,2);

-- Comments
INSERT INTO comments(user_id, post_id, content) VALUES
(2,1,'Nice'),
(3,1,'Great'),
(1,2,'Cool');

-- Friends
INSERT INTO friends(user_id, friend_id, status) VALUES
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');
-- req1
create view vw_UserInfo as
select 
   user_id, 
   username,
   email,
   created_at
from users;

-- req2
create view vw_PostStatistics as
select 
 p.post_id,
 p.content,
 u.username,
 l.count(user_id), c.count(comment_id)
from posts p
inner join users u
on u.user_id = p.user_id
left join likes l
on p.post_id = l.post_id
left join comments c
on c.post_id = p.post_id 
group by p.post_id,  p.content, u.username;

-- req3
delimiter $$

create procedure register_user (
    in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin
    if exists (
        select 1
        from users
        where email = p_email
    ) then

        signal sqlstate '45000'
        set message_text = 'Email da duoc su dung';

    else

        insert into users(username, password, email)
        values (p_username, p_password, p_email);

    end if;
end $$

delimiter ;

call register_user(
    'hung',
    '123456',
    'vuanhduc@gmail.com'
);

-- req4
delimiter $$

create procedure sp_create_post (
    in p_user_id int,
    in p_content text,
    out p_post_id int
)
begin
    insert into posts (user_id, content) 
    values (p_user_id, p_content);
    
    set p_post_id = last_insert_id();
end $$

delimiter ;
 -- req5
 delimiter $$

create procedure sp_get_friends_paginated (
    in p_user_id int,
    in p_limit int,
    in p_offset int
)
begin
    select 
        u.username, 
        u.email
    from friends f
    join users u on (f.friend_id = u.user_id)
    where f.user_id = p_user_id and f.status = 'accepted'
    limit p_limit offset p_offset;
end $$

delimiter ;

-- req6
create index idx_post_created_at on posts(created_at);




   
   