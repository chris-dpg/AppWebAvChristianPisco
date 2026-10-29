using System;
using System.Collections.Generic;
using System.Data;
using System.Web;

namespace WebAppPoliMusicV2.BLL
{
    public class Song
    {
        private string strConnectionString;
        public Song(string strConnString)
        {
            strConnectionString = strConnString;
        }

        public int Save(Entities.Song song)
        {
            return new DAL.Song(strConnectionString).Save(song);
        }

        public DataTable Read()
        {
            return new DAL.Song(strConnectionString).Read();
        }

        public DataTable ReadById(int idSong)
        {
            return new DAL.Song(strConnectionString).ReadById(idSong);
        }

        public int Update(Entities.Song song)
        {
            return new DAL.Song(strConnectionString).Update(song);
        }

        public int Delete(int idSong)
        {
            return new DAL.Song(strConnectionString).Delete(idSong);
        }

        public int IncrementPlays(int idSong)
        {
            return new DAL.Song(strConnectionString).IncrementPlays(idSong);
        }

        public int CheckExistSong(string songName)
        {
            return new DAL.Song(strConnectionString).CheckExistSong(songName);
        }

        public string ValidationsRequired(Entities.Song song)
        {
            if (song == null)
            {
                return "Song data is required!";
            }
            if (string.IsNullOrEmpty(song.SongName) || song.SongName.Trim() == string.Empty)
            {
                return "Song name is required!";
            }
            if (song.SongName.Length > 50)
            {
                return "Song name can not be longer than 50 characters!";
            }
            if (string.IsNullOrEmpty(song.SongPath) || song.SongPath.Trim() == string.Empty)
            {
                return "Song path is required!";
            }
            if (song.SongPath.Length > 255)
            {
                return "Song path can not be longer than 255 characters!";
            }
            return string.Empty;
        }

        public string ValidationsDuplicated(Entities.Song song)
        {
            if (CheckExistSong(song.SongName) != 0)
            {
                return "Song name already registered!";
            }
            return string.Empty;
        }

        public string ValidationsForSave(Entities.Song song)
        {
            string returnValue = ValidationsRequired(song);
            if (returnValue != string.Empty)
            {
                return returnValue;
            }
            return ValidationsDuplicated(song);
        }
    }

}
