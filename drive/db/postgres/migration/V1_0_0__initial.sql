create table acl_entries (
    acl_id uuid not null,
    user_id uuid not null,
    type varchar(255) not null check ((type in ('DIRECT', 'INHERITED'))),
    permission varchar(255) not null check (
        (
            permission in ('OWNER', 'MANAGE', 'WRITE', 'READ')
        )
    ),
    granted_at timestamp(6) with time zone not null,
    expires_at timestamp(6) with time zone,
    has_expiration boolean not null,
    primary key (acl_id, user_id, type)
);

create table acls (
    id uuid not null,
    resource_id uuid not null,
    resource_type varchar(255) not null check ((resource_type in ('FILE', 'FOLDER'))),
    resource_owner_id uuid not null,
    created_at timestamp(6) with time zone not null,
    updated_at timestamp(6) with time zone not null,
    primary key (id)
);

create table file_sharings (
    file_id uuid not null,
    shared_to uuid,
    shared_by uuid,
    virtual_folder uuid,
    shared_at timestamp(6) with time zone
);

create table files (
    id uuid not null,
    creator_id uuid not null,
    owner_id uuid not null,
    folder_id uuid not null,
    checksum_algorithm varchar(255) not null check (
        (
            checksum_algorithm in ('CRC_32', 'MD5', 'SHA_256')
        )
    ),
    checksum_value varchar(255) not null,
    size_in_bytes bigint not null,
    name varchar(255) not null,
    content_type varchar(255),
    created_at timestamp(6) with time zone not null,
    updated_at timestamp(6) with time zone not null,
    deleted_at timestamp(6) with time zone,
    primary key (id)
);

create table folder_sharings (
    folder_id uuid not null,
    shared_to uuid,
    shared_by uuid,
    virtual_folder uuid,
    shared_at timestamp(6) with time zone
);

create table folders (
    id uuid not null,
    creator_id uuid not null,
    owner_id uuid not null,
    type varchar(255) not null check ((type in ('ROOT', 'NORMAL', 'INBOX'))),
    parent_folder_id uuid,
    name varchar(255) not null,
    created_at timestamp(6) with time zone not null,
    updated_at timestamp(6) with time zone not null,
    deleted_at timestamp(6) with time zone,
    primary key (id)
);

create table outbox (
    id uuid not null,
    context_id uuid not null,
    context_position bigint not null,
    event_key varchar(255) not null,
    payload_class varchar(255) not null,
    payload jsonb,
    registered_at timestamp(6) with time zone not null,
    primary key (id)
);

create table users (
    id uuid not null,
    quota_bytes bigint not null,
    requested_quota_bytes bigint,
    requested_quota_at timestamp(6) with time zone,
    primary key (id)
);

alter table
    if exists file_sharings
add
    constraint file_sharings_fk foreign key (file_id) references files;

alter table
    if exists folder_sharings
add
    constraint folder_sharings_fk foreign key (folder_id) references folders;