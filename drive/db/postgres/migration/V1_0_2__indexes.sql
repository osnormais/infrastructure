-- ============================================
-- TABLE: users
-- ============================================
-- No additional indexes needed (access exclusively via PK)
-- ============================================
-- TABLE: files
-- ============================================
-- UNIQUE: unique name per folder (active records only)
-- Covers: existsByFolderIdAndName(), findAllByFolder() by folder_id
CREATE UNIQUE INDEX idx_files_uq_folder_name ON files(folder_id, name)
WHERE deleted_at IS NULL;
-- Fixed queries
CREATE INDEX idx_files_owner_active ON files(owner_id)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_id_owner_active ON files(id, owner_id)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_owner_size_active ON files(owner_id, size_in_bytes)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_folder_active ON files(folder_id)
WHERE deleted_at IS NULL;
-- searchVisible() — Dynamic filters (Bitmap combine)
CREATE INDEX idx_files_name_active ON files(name)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_name_trgm_active ON files USING GIN (name gin_trgm_ops)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_creator_active ON files(creator_id)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_content_type_active ON files(content_type)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_content_type_trgm_active ON files USING GIN (content_type gin_trgm_ops)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_size_active ON files(size_in_bytes)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_created_at_active ON files(created_at)
WHERE deleted_at IS NULL;
CREATE INDEX idx_files_updated_at_active ON files(updated_at)
WHERE deleted_at IS NULL;
-- ============================================
-- TABLE: file_sharings
-- ============================================
-- UNIQUE: one share per user per file
CREATE UNIQUE INDEX idx_file_sharings_uq_share ON file_sharings(file_id, shared_to)
WHERE shared_to IS NOT NULL;
CREATE INDEX idx_file_sharings_file_id ON file_sharings(file_id);
CREATE INDEX idx_file_sharings_virtual_folder ON file_sharings(virtual_folder)
WHERE virtual_folder IS NOT NULL;
CREATE INDEX idx_file_sharings_shared_to ON file_sharings(shared_to)
WHERE shared_to IS NOT NULL;
-- ============================================
-- TABLE: folders
-- ============================================
-- UNIQUE: unique name per parent folder (active records only)
-- Covers: existsByParentIdAndName(), findAllByParent() by parent_folder_id
CREATE UNIQUE INDEX idx_folders_uq_parent_name ON folders(parent_folder_id, name)
WHERE deleted_at IS NULL;
-- UNIQUE: one ROOT per owner
CREATE UNIQUE INDEX idx_folders_uq_owner_root ON folders(owner_id)
WHERE type = 'ROOT';
-- UNIQUE: one INBOX per owner
CREATE UNIQUE INDEX idx_folders_uq_owner_inbox ON folders(owner_id)
WHERE type = 'INBOX';
-- Fixed queries
CREATE INDEX idx_folders_owner_type ON folders(owner_id, type);
CREATE INDEX idx_folders_id_owner ON folders(id, owner_id);
CREATE INDEX idx_folders_parent_active ON folders(parent_folder_id)
WHERE deleted_at IS NULL;
-- Future searchVisible() — Dynamic filters (Bitmap combine)
CREATE INDEX idx_folders_name_active ON folders(name)
WHERE deleted_at IS NULL;
CREATE INDEX idx_folders_name_trgm_active ON folders USING GIN (name gin_trgm_ops)
WHERE deleted_at IS NULL;
CREATE INDEX idx_folders_creator_active ON folders(creator_id)
WHERE deleted_at IS NULL;
CREATE INDEX idx_folders_owner_active ON folders(owner_id)
WHERE deleted_at IS NULL;
CREATE INDEX idx_folders_type_active ON folders(type)
WHERE deleted_at IS NULL;
CREATE INDEX idx_folders_created_at_active ON folders(created_at)
WHERE deleted_at IS NULL;
CREATE INDEX idx_folders_updated_at_active ON folders(updated_at)
WHERE deleted_at IS NULL;
-- ============================================
-- TABLE: folder_sharings
-- ============================================
-- UNIQUE: one share per user per folder
CREATE UNIQUE INDEX idx_folder_sharings_uq_share ON folder_sharings(folder_id, shared_to)
WHERE shared_to IS NOT NULL;
CREATE INDEX idx_folder_sharings_folder_id ON folder_sharings(folder_id);
CREATE INDEX idx_folder_sharings_virtual_folder ON folder_sharings(virtual_folder)
WHERE virtual_folder IS NOT NULL;
CREATE INDEX idx_folder_sharings_shared_to ON folder_sharings(shared_to)
WHERE shared_to IS NOT NULL;
-- ============================================
-- TABLE: acls
-- ============================================
-- UNIQUE: one ACL per resource
CREATE UNIQUE INDEX idx_acls_uq_resource ON acls(resource_id, resource_type);
-- Partial indexes by type for hasAccessByUser()
CREATE INDEX idx_acls_resource_file ON acls(resource_id, resource_owner_id)
WHERE resource_type = 'FILE';
CREATE INDEX idx_acls_resource_folder ON acls(resource_id, resource_owner_id)
WHERE resource_type = 'FOLDER';
-- ============================================
-- TABLE: acl_entries
-- ============================================
-- Partial indexes by expiration type for hasAccessByUser()
CREATE INDEX idx_acl_entries_user_no_expiry ON acl_entries(acl_id, user_id)
WHERE has_expiration = false;
CREATE INDEX idx_acl_entries_user_expires ON acl_entries(acl_id, user_id, expires_at)
WHERE has_expiration = true;