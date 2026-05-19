Config = {}

function DependencyCheck(data)
    for k, v in pairs(data) do
        if GetResourceState(k):find('started') ~= nil then
            return v
        end
    end
    return false
end

local frameworks = {
    ['es_extended'] = 'esx',
    ['qb-core']     = 'qb',
    ['qbx_core']    = 'qb',
}

Config.Framework = DependencyCheck(frameworks) or 'none'

-- Hours a story stays visible before it expires (default 24)
Config.StoryDurationHours = 24

Config.App = {
    id          = 'phone_framebook',
    label       = 'Framebook',
    category    = 'Social',
    creator     = 'Quasar Store',
    description = 'Connect with friends on Framebook — the social network for your city.',
    age         = '13+',
    appStoreOnly = true,
    sizeMb      = 245,
    extraDescription = {
        {
            header = 'Share Your Moments',
            head   = 'Post photos and stories with friends in the city',
            image  = 'https://i.ibb.co/8ZkSJzk/imagen-2026-05-16-230149390.png',
            footer = 'Express yourself and stay connected',
        },
        {
            header = 'Share Your Daily Life',
            head   = 'Post photos, moments and updates from your adventures around the city',
            image  = 'https://i.ibb.co/JWqpQ4Tt/imagen-2026-05-16-230303432.png',
            footer = 'Let everyone follow your story',
        },
        {
            header = 'Connect with Friends',
            head   = 'Send friend requests, follow players and chat in real time',
            image  = 'https://i.ibb.co/9kn4gvgN/imagen-2026-05-16-230240499.png',
            footer = 'Build your social network in the city',
        },
        {
            header = 'React & Engage',
            head   = 'Like, comment, share and react with 6 different reactions',
            image  = 'https://i.ibb.co/rRpLjfMW/imagen-2026-05-16-230327513.png',
            footer = 'Stay engaged with your community',
        },
        {
            header = 'Chat with Friends',
            head   = 'Send messages, share moments and stay connected in real time',
            image  = 'https://i.ibb.co/CKN8xLvF/imagen-2026-05-16-230448308.png',
            footer = 'Keep the conversation alive everywhere',
        },
    },
}

Config.Locale = {
    -- General
    appName            = 'Framebook',
    loading            = 'Loading...',
    error              = 'An error occurred',
    success            = 'Success',
    cancel             = 'Cancel',
    confirm            = 'Confirm',
    save               = 'Save',
    delete             = 'Delete',
    edit               = 'Edit',
    share              = 'Share',
    close              = 'Close',

    -- Login / Register
    loginSubtitle      = 'Connect with friends and the world around you.',
    loginName          = 'e.g., John Doe',
    loginUsername      = 'e.g., john_doe',
    loginBio           = 'Bio (optional)',
    loginBtn           = 'Create Account',
    loginWelcome       = 'Welcome to Framebook!',

    -- Navigation
    navHome            = 'Home',
    navFeeds           = 'Feeds',
    navNotifications   = 'Notifications',
    navFriends         = 'Friends',
    navProfile         = 'Profile',
    navMessages        = 'Messages',

    -- Feed tabs
    feedAll            = 'All',
    feedFavorites      = 'Favorites',
    feedFriends        = 'Friends',

    -- Posts
    whatsOnMind        = "What's on your mind?",
    createPost         = 'Create Post',
    postPublish        = 'Post',
    postPhoto          = 'Photo',
    postCamera         = 'Camera',
    postFeeling        = 'Feeling',
    postDelete         = 'Delete Post',
    postDeleteConfirm  = 'Are you sure you want to delete this post?',
    postShared         = 'Post shared!',
    postDeleted        = 'Post deleted',
    addToPost          = 'Add to your post',

    -- Reactions
    like               = 'Like',
    love               = 'Love',
    haha               = 'Haha',
    wow                = 'Wow',
    sad                = 'Sad',
    angry              = 'Angry',

    -- Comments
    comment            = 'Comment',
    addComment         = 'Write a comment...',
    noComments         = 'No comments yet. Be the first!',

    -- Stories
    createStory        = 'Create a Story',
    addToStory         = 'Add to Story',
    noStories          = 'No stories to show',
    yourStory          = 'Your story',
    storyExpired       = 'Story expired',
    deleteStory        = 'Delete Story',
    deleteStoryConfirm = 'Delete this story?',
    storyDeleted       = 'Story deleted',

    -- Friends
    friends            = 'Friends',
    addFriend          = 'Add Friend',
    friendRequestSent  = 'Request Sent',
    acceptFriend       = 'Accept',
    declineFriend      = 'Decline',
    removeFriend       = 'Unfriend',
    follow             = 'Follow',
    following          = 'Following',
    followers          = 'Followers',
    noFriends          = 'No friends yet',
    peopleYouMayKnow   = 'People You May Know',
    messageBtn         = 'Message',

    -- Profile
    editProfile        = 'Edit Profile',
    coverPhoto         = 'Cover Photo',
    profilePhoto       = 'Profile Photo',
    bio                = 'Bio',
    noPosts            = 'No posts yet',
    saveChanges        = 'Save Changes',

    -- Notifications
    notifications      = 'Notifications',
    noNotifications    = 'No notifications yet',
    likedPost          = 'liked your post',
    commentedPost      = 'commented on your post',
    friendRequestNotif = 'sent you a friend request',
    friendAccepted     = 'accepted your friend request',
    sharedPost         = 'shared your post',
    reacted            = 'reacted to your post',

    -- Chat
    messages           = 'Messages',
    typeMessage        = 'Aa',
    send               = 'Send',
    noMessages         = 'No messages yet. Say hello!',
    online             = 'Active now',
    offline            = 'Offline',
    noChats            = 'No conversations yet',

    -- Favorites
    favorites          = 'Favorites',
    addToFavorites     = 'Add to Favorites',
    removeFromFavorites = 'Remove from Favorites',
    addedToFav         = 'Added to Favorites!',
    removedFromFav     = 'Removed from Favorites',
    savePost           = 'Save Post',
    savedPosts         = 'Saved Posts',

    -- Account / Auth
    forgotAccount      = 'Already have an account?',
    logOut             = 'Log Out',
    loggedOut          = 'Logged out',
    deleteAccount      = 'Delete Account',
    deleteAccountConfirm = 'Permanently delete your account? This cannot be undone.',
    yesDeleteAccount   = 'Yes, Delete Account',
    accountDeleted     = 'Account deleted',
    yourAccounts       = 'Your Accounts',
    noAccountsFound    = 'No accounts found for this character',

    -- Profile
    userNotFound       = 'User not found',
    postsLabel         = 'Posts',
    nameRequired       = 'Name is required',
    usernameRequired   = 'Please enter a username',
    profileSaved       = 'Profile saved!',
    unfollow           = 'Unfollow',

    -- Stories
    storyAdded         = 'Story added!',

    -- Social toasts
    alreadyFriends       = 'Already friends!',
    requestAlreadySent   = 'Request already sent!',
    playerOffline        = 'Player is not online right now',
    friendRequestSentToast = 'Friend request sent!',
    nowFriendsWith       = 'Now friends with',
    followingToast       = 'Following!',
    unfollowedToast      = 'Unfollowed',

    -- Search
    searchPlaceholder  = 'Search Framebook...',

    -- Post empty state
    postEmpty          = 'Write something or add a photo!',

    -- Misc UI labels
    friendRequests     = 'Friend Requests',
    reel               = 'Reel',
    allCaughtUp        = "You're all caught up",
}
